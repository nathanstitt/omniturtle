
##########################################################################################
# A collection of usefull utilities for the command line scripts that maintain the site.
#
# Copyright 2001, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# Accordingly, you may modify this module as you wish, but if you redistribute a
# modified version, I request that this copyright notice remain attached to the
# file, along with a note listing the modifications you have made.
##########################################################################################
# namespace
package OmniTurtle::ScriptUtils;


use strict;


my $VERSION = '0.';

sub new {
    my $pkg = shift;
    my $self; { my %hash; $self = bless(\%hash, $pkg); }
    return $self;
}



# A bit of code to make sure the scripts don't trample all over themselves
sub pidfile {
    my ($self,$pidfile) = @_;
    if (-e $pidfile){
	open (PIDFILE, $pidfile) || die "unable to open to pid file $pidfile";
	my $running = <PIDFILE>;
	close PIDFILE;
	# probably should just test for /proc/xxx here but, hey gotta use awk somehow :)
	my $still_going=`ps ax|awk  '{ print \$1 }' |grep $running 2>&1`;
	if (!$still_going){
	    warn "We seem to have met an untimely demise while running earlier.. pid was $running";
	} else {
	    return;
	}
    }
    open (PIDFILE, ">$pidfile") || die "unable to write to pid file $pidfile";
    print PIDFILE $$;
    close PIDFILE;
    return 1;
}



sub make_database_connection {
    my $self=shift;
    return  DBI->connect("DBI:Pg:dbname=omniturtle", "", "") || die "can't connect!";
}
1; 
