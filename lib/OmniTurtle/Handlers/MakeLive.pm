package OmniTurtle::Handlers::SubmitBook;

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
warn "----------------------";
    my $r = shift;
     $cgi = new CGI::Minimal;

     $dbh = DBI->connect("DBI:Pg:dbname=omniturtle", "", "") || die "can't connect!";


    my $t =  Template->new
	({
	  INCLUDE_PATH  => '/var/www/templates',
	  EVAL_PERL	=> 1,
	  COMPILE_DIR	=> '/var/www/compiled-templates',
	  COMPILE_EXT	=> '.temp',
	  ABSOLUTE      => 1,
	 }) || die $Template::ERROR, "\n";


    my (%vars,$template,$errors,$directory)=(undef);

    if ($cgi->param('submit') eq 'Process'){
	($directory,$errors)=&new_book($cgi->param('username'));
	if (scalar (@{$errors})){
	    $template='books/process/errors.html';

	    %vars=(
		   errors => $errors,
		   user   => $cgi->param('username'),
		  );
	} else {
	    $template='books/process/new_book.html';
	    %vars=(
		   email	  => $cgi->param('useremail'),
		   xml_file_url	  => $c{url}{tempbooks}."/".$directory."/file.xml",
		   xml_file	  => $c{dir}{tempbooks}."/".$directory."/file.xml",
		   book_base	  => $c{url}{tempbooks}."/".$directory."/",
		  );
	}
    }
warn $template;
warn Dumper($vars{'errors'});

    $r->content_type('text/html');
    $r->send_http_header;
    $t->process($template, \%vars) || die $t->error();

    return 'OK';
}

sub _rand_name {
    my $num = shift;
    my $tempdir=undef;
    for (my $i=0;$i<=$num;$i++){
	$tempdir.=chr(int(rand(25)+(97)));
    }
    return $tempdir;
}

sub new_book {
    my $user=shift;

    my ($directory,$tempdir,$x,@errors)=(undef);
    ($directory = $user) =~ s/\W//g;
    $directory.='-'.&_rand_name(6);

    $tempdir   = $c{dir}{tempbooks}."/$directory";

    while ((-e $tempdir) && ($x++ <100)){
	$tempdir   = $c{dir}{tempbooks}."/$directory";
    }

    if (! -e $tempdir){
	mkdir($tempdir,0777) || die "unable to create $tempdir";
	mkdir($tempdir."/.tmp",0777) || die "unable to create $tempdir";
    } else {
	die "unable to find proper temp dir for xml file.  Tried $tempdir";
    }

    open (SPEC_FILE,">$tempdir/.tmp/file.spec") || die "unable to write to $tempdir/.tmp/file.spec";
    print SPEC_FILE $cgi->param('specfile');
    close (SPEC_FILE);

    open (BOOK_FILE,">$tempdir/.tmp/file.book") || die "unable to write to $tempdir/.tmp/file.book";
    print BOOK_FILE $cgi->param('mainfile');
    close (BOOK_FILE);

    my $t=new OmniTurtle::Text2XML
	( 'spec' => "$tempdir/.tmp/file.spec",
	  'book' => "$tempdir/.tmp/file.book",
	  'xml'  => "$tempdir/file.xml",
	);

    if ((!$t->isvalid) || (!$cgi->param('useremail') || (!$user))){
	foreach ($t->errors){
	    push @errors, "Spec file: $_";
	}
	push @errors,'Email address was not given' if (!$cgi->param('useremail'));
	push @errors,'Name was not given' if (!$user);
    } else {
	$t->transform;
	link $c{files}{processing}."/stage1.html","$tempdir/index.html" || die "unable to link ".$c{files}{processing}."/stage1.html to $tempdir/index.html";
	my $book_author=$t->author_first_name.' '.$t->author_other_name.' '.$t->author_last_name;
	my $sqlstmt="insert into books_pending
            (user_name,user_email,book_author,book_title,file_location,may_use,stage,date_submitted)
        values
            (".$dbh->quote($user).
            ",".$dbh->quote($cgi->param('useremail')).
            ",".$dbh->quote($book_author).
            ",".$dbh->quote($t->book_title).
            ",'$directory'";

	if ($cgi->param('mayuse')){
	    $sqlstmt.=",1";
	} else {
	    $sqlstmt.=",0";
	}
	$sqlstmt.=",1,now())";

	if ( ! $dbh->do($sqlstmt)){
	    push (@errors,"SQL ERROR Encountered with $sqlstmt:".$dbh->errstr);
	}
    }

    return ($directory,\@errors);
}


1;
