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

    my $dbh = DBI->connect("DBI:Pg:dbname=omniturtle", "www-data", "") || die "can't connect!";

    my $t =  Template->new
	({
	  INCLUDE_PATH  => $c{dir}{templates},
	  EVAL_PERL	=> 1,
	  COMPILE_DIR	=> $c{dir}{compile_to},
	  COMPILE_EXT	=> '.temp',
	  ABSOLUTE      => 1,
	 }) || die $Template::ERROR, "\n";

    my (%vars,$sqlstmt,$template,$errors,$directory,$message)=(undef);

    my $op = $cgi->param('op');

    if ($op eq "approve"){

	my $book_id=$cgi->param('id');
	$message="Book ID $book_id has been ";
	if ($cgi->param('approve') eq "y"){
	    $message.="approved";
	    $sqlstmt="update books_pending set stage = 6 where id=".$dbh->quote($book_id);
	} else {
	    $message.="disapproved";
	    $sqlstmt="update books_pending set stage = 5 where id=".$dbh->quote($book_id);
	}
	$dbh->do($sqlstmt) || die "unable to $sqlstmt\n".$dbh->errstr;

    }
    $sqlstmt="select book_title,book_author,id,file_location,date_submitted,stage from books_pending where stage < 5 order by date_submitted,stage";

    my $sth = $dbh->prepare($sqlstmt) || die "unable to $sqlstmt\n".$dbh->errstr;

    $sth->execute() || die "unable to $sqlstmt\n".$dbh->errstr;
    %vars=(
	   rows	  => $sth,
	   approve_url => '/bin/review-books?op=approve',
	   working_base => $c{url}{tempbooks},
	   message => $message,
	  );

    $template='books/process/review-pending.html';
    $t->process($template, \%vars) || die $t->error();
    $sth->finish;
    $dbh->disconnect;
    return 'OK';
}




1;
