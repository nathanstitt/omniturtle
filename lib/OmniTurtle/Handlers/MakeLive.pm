package OmniTurtle::Handlers::MakeLive;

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
use strict;
use Data::Dumper;
use CGI::Minimal;
use Template;
use OmniTurtle::Text2XML;
use OmniTurtle::Config ();
use vars qw(%c $cgi $dbh);
*c = \%OmniTurtle::Config::c;


sub handler {

    my $r = shift;

    $r->content_type('text/html');

    $r->send_http_header;

    $cgi = new CGI::Minimal;

    $dbh = DBI->connect("DBI:Pg:dbname=omniturtle", "", "") || die "can't connect!";

    my $t =  Template->new
	({
	  INCLUDE_PATH  => $c{dir}{templates},
	  EVAL_PERL	=> 1,
	  COMPILE_DIR	=> $c{dir}{compile_to},
	  COMPILE_EXT	=> '.temp',
	  ABSOLUTE      => 1,
	 }) || die $Template::ERROR, "\n";

    my $dbh = DBI->connect("DBI:Pg:dbname=omniturtle", "", "") || die "can't connect!";

    my (%vars,$sqlstmt,$template,$errors,$directory)=(undef);

    my $op = $cgi->param('op');
    if (!$op){


	$sqlstmt="select book_author,id,file_location,may_use from books_pending";

	my $sth = $dbh->prepare($sqlstmt) || die "unable to $sqlstmt\n".$dbh->errstr;

	$sth->execute() || die "unable to $sqlstmt\n".$dbh->errstr;
	%vars=(
	       rows	  => $sth,
	      );

	$template='books/process/review-pending.html';
	$t->process($template, \%vars) || die $t->error();
	$sth->finish;

    }



    return 'OK';
}



sub show_pending {

    my $dbh = DBI->connect("DBI:Pg:dbname=omniturtle", "", "") || die "can't connect!";

    my $sqlstmt="select id,file_location,may_use from books_pending";

    my $sth = $dbh->prepare($sqlstmt) || die "unable to $sqlstmt\n".$dbh->errstr;

    $sth->execute() || die "unable to $sqlstmt\n".$dbh->errstr;

    return ('books/process/review-pending.html');

}

1;
