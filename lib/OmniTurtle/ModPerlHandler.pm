package OmniTurtle::ModPerlHandler;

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

my $DEBUG = 1;
my $DB_DEBUG = 0;
my $PARANOID = 1;

use Data::Dumper;

sub handler {
    my $r = shift;

    my $Omni = OmniTurtle->instance();

    #    $Omni->fire_it_up();

    # Manually log in 'god' for debugging  use
    #$Omni->{'user'}->{'uid'}=1;



    warn "---------------------------------------------------------------------------------\n";
    $Omni->set_cookie();

    # set our cookie
    $Omni->set_cookie();

    # send our header
    $Omni->{'apache'}->content_type('text/html');


    if (defined $Omni->{'template'}){
	print $Omni->template->output();
    } else {
	print "Content-Type: text/html\n\n";
	print "<h2>$ENV{'REQUEST_URI'} Not found!</h2>";
    }

    print "<hr>Internal Debug!<hr>\n";

    $Omni->flush_errors();

 #   use Data::Dumper;
#    print "<pre>\n";
#    print $Omni->cgi->htmlize(Dumper \$Omni);
 #   print "</pre>";
 #   print "<hr>\n";
  #  print $Omni->{'cgi'}->calling_parms_table;
    $Omni->cleanup_your_mess();
    undef $OmniTurtle::_instance;
    return 'OK';
}



1;
