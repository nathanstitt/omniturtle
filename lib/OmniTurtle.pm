package OmniTurtle;

##########################################################################################
# Copyright 2001, Nathan Stitt.  All rights reserved.
#
# This module is free software; you can redistribute it and/or modify it
# under the terms of either:
# a) the GNU General Public License as published by the Free Software
#   Foundation; either version 2, or (at your option) any later version,
# or
# b) the "Artistic License" which comes with this module.
#
# The most recent version and docs are available at:
# http://www.stitt.org/
##########################################################################################

use strict;
use base qw(Class::Singleton);
use OmniTurtle::ErrorHandler;
use CGI::Minimal;
use Apache::Session::Postgres;
use Template;
use Time::CTime;
use CGI::Cookie;
use DBI;
my $DEBUG = 0;

# 
# Simply creates a new blessed object in package OmniTurtle.
# This is not called "new" because $Omni is a Class::Singleton
# See perldoc Class::Singleton for more about that.
#
sub _new_instance {
  my $pkg = shift;
  my $class = ref( $pkg ) || $pkg;
  my $self = bless( {}, $class );
  return $self;
}

##
# If i had to pick the most important method of the bunch
# this would be it.  This goes out an populates the
# $Omni struct.  Of course we all know that perl doesn't 
# have structs, but this will be our little secret, ok?
#
# This calls the subroutines below
# to populate various bits of the object. Order is
# important, since some init methods rely on others
# already being there.
##
sub fire_it_up {

    my $self = shift;

    $self->{'error'}=new OmniTurtle::ErrorHandler;

    # add the mod_perl request object to our 'struct'
    $self->{'apache'}=Apache->request();

    # add our hacked up CGI::Minimal object
    $self->{'cgi'} = new CGI::Minimal;

    # add our all important database connection!
    $self->{'sql'} = DBI->connect("DBI:Pg:dbname=omniturtle", "", "") || die "can't connect!";

    #get our cookies
    $self->get_cookies();

    # set the session object.
    $self->_set_sessions();

    $self->{'template'} =  Template->new
	({
	  INCLUDE_PATH  => '/var/www/templates',
	  EVAL_PERL	=> 1,
	  COMPILE_DIR	=> '/var/www/compiled-templates',
	  COMPILE_EXT	=> '.temp',
	 }) || die $Template::ERROR, "\n";
}

# a bunch of generic functions so we can do things like:
# $Omni->cgi->param() rather than $Omni->{'cgi'}->param().  I think
# it just looks a lot neater this way, and it helps
# to enforce our use strict param.   Of course this
# comes with a cost, as it adds a few milliseconds on
# to our request.  I don't use them internally for that
# reason, but I encourage you to do so in your code.

sub apache	{ return $_[0]->{'apache'};   }
sub template    { return $_[0]->{'template'}; }
sub cgi 	{ return $_[0]->{'cgi'};      }
sub sql 	{ return $_[0]->{'sql'};      }
sub error       { return $_[0]->{'error'};    }
sub user 	{ return $_[0]->{'user'};     }

# Order is just as important here as it is in the fire_it_up method above.
# Modules depend on the the sql connection and the two session hashes.

# If we do not undef them before the sessions and the sql, then you get weird coredumps
# and you will do the following:

# Coredump at 9:30 pm.  Twiddle code around untill midnight, adding print statements,
# untill you narrow the problem down to attempting to write the hash to database.
# Download newest Apache::Session, postgres, and DBI code.  Still coredump.  Pore through
# Apache::Session code untill 2:30 am.  Start up debugger and step through code.  Eyes are
# so bleary that you still miss the obious fact that Apache::Session is trying to
# use a sql connection that no longer exists.

# Sentence the Apache::Session author to eternal damnation and resolve
# to write a better module yourself. Stagger to bed at 4:30 am.

# Wake up next morning, immediatly spot the problem and go back to bed.  Write long diatribes such as
# this one into source code for no appearent reason other than to increase the line count.

# DONT LET THIS HAPPEN TO YOU!

sub cleanup_your_mess {
    my $self = shift;

    undef $self->{'perms'};

    untie %{$self->{'site'}};

    untie %{$self->{'user'}};

    $self->{'sql'}->disconnect;

    undef $self->{'sql'};
    foreach my $key (keys %{$self}) {
	delete $self->{$key};
    }
    $self = {};
    undef $self;
    warn "cleaned up!";

}

sub DESTROY {
  my $self = shift;
  warn scalar(localtime)." <<Another ", ref( $self ), " bites the dust>>\n"	if $DEBUG;
}






sub _set_sessions {
  my $self = shift;

  $self->{SESSION_KEY} = $self->{'cookies'}->{bbcookie} || undef;

  $self->{GOT_COOKIE} = 1 if ($self->{SESSION_KEY});

  undef my (%user_session);

  unless (
	  eval {
	      tie %user_session, 'Apache::Session::Postgres', $self->{SESSION_KEY},
		  { Handle => $self->{'sql'}, Commit => 0 };
	  }) {
      warn "  (OmniTurtle::set_session) Invalid session cookie: $@"	if $DEBUG; 
      tie %user_session, 'Apache::Session::Postgres', undef,
	  { Handle => $self->{'sql'}, Commit => 0 };
      $self->{SESSION_KEY}=$self->{user}->{'_session_id'};
  }

  # make Session a member of $self
  $self->{'user'} = \%user_session;
  warn scalar(localtime)."  (OmniTurtle::set_session) SESSION KEY is ".$self->{user}->{'_session_id'} if $DEBUG;
  return $self;
}

# puts all cookies into
# $self->{'cookies'}
sub get_cookies {
  my $self = shift;
  my $cookie = $self->{'apache'}->header_in('Cookie');
  my @cookies = split /;\s*/, $cookie;
  my $cookie_jar = {};
  foreach my $cookie_crumb (@cookies) {
    my ($name, $val) = split /=/, $cookie_crumb;
    $self->{cookies}->{$name} = $val;
  }
  return $self;
}


# Function _handle_cookies
# Sets cookies to the browser.
# Gets domain, path, session from Scoop object
# Calculates time.
sub set_cookie {
    my $self = shift;
    my $op = shift;


    # Expirey time = user pref or global, or default of 1 30-day month
    my $adj = 2592000;

    my $expire = $adj + time(); # offset the time

    # Now we plonk our formatted string into a var for use.. 
    my $expire_formatted = &Time::CTime::strftime('%a, %d %b %Y %X GMT', localtime($expire));
	
    # Get cookie domain and path from config and vars, respectively
    my $cookie_domain =  $ENV{'HTTP_HOST'};# "charlie-brown.stitt.org"; #$S->CONFIG()->{cookie_host};
    my $cookie_path = "/";# $S->{UI}->{VARS}->{rootdir} || '/';
	
    # If the user wants to logout, set a blank cookie
    # and reset all the user data
    if ($op eq 'logout') {
	warn "  (OmniTurtle::CookieUtils) Logout requested. Resetting user and cookies.\n" 	if ($DEBUG);
	$self->apache->header_out('Set-Cookie' => "bbcookie=;expires=$expire_formatted;path=$cookie_path;domain=$cookie_domain");
    }


    my $cookie=$self->user->{'_session_id'};
    # If the cookie we have doesn't match their session id, send a new one. Whee!!
    if ($self->{cookies}->{'bbcookie'} ne $cookie) {
	warn "  (OmniTurtle::CookieUtils) Setting fresh cookie session=$cookie;expires=$expire_formatted;path=/;domain=$cookie_domain\n" if ($DEBUG);
	my $c = new CGI::Cookie(-name    =>  'bbcookie',
				-value   =>  $cookie,
				-path    =>  '/',
				-expires =>  '+3M');
	$self->apache->header_out('Set-Cookie',$c);
    }

    # That's it.
    return;
}


1;

__END__


create table Errors
(
 error_id SERIAL,
 message VARCHAR(100),
 email_flag char(1) default 't' check (email_flag in ('t','f')),
 severity integer,
 module char(25),
 line integer,
 occured integer
)
