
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

    my $class = ref( $pkg ) || $pkg;

    my $self = bless( {}, $class );
    $self->{'live'}=1;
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

sub set_type {
     my ($self,$type) = @_;
     if ($type eq "live"){
	 $self->{'live'}=1;
     } else {
	 $self->{'live'}=undef;
     }
     return $self->{'live'};
}

sub live {
     my ($self) = @_;
     return $self->{'live'};
}

sub stage {
    my ($self,$stage) = @_;
    $self->{'stage'}=$stage if ($stage);
    return $self->{'stage'};
}

sub upperlinks {
    my ($self,$file,$c) = @_;
    $file=~s/$c->{dir}{books}//;
    my ($new_header,$url,$link)=();
    my @links=split /\//,$file;
    my $url_base=$c->{url}{books};
    my ($book,$collection)=($links[2],$links[1]);
warn $book,$collection;
    foreach (@links){
	next if ((!m/\w/) || (m/\.html$/));
	if ($url){
	    $url.="$_/";
	} else {
	    $url="$url_base/$_/";
	}
	s/_/ /g;
	if ($link){
	    $link.="&nbsp;&nbsp;::&nbsp;&nbsp;";
	}
	$link.="<a href=\"$url\">$_</a>";
    }
    $new_header.="&nbsp;&nbsp;::&nbsp;&nbsp;$link" if $link;

    return ($new_header,$book,$collection);
}

sub make_html_links {
    my ($self,$file,$replacement,$c) = @_;
    undef $/;

    my ($upperlink,$book,$collection) = $self->upperlinks($file,$c);
    $book=$c->{url}{books}."/$collection/$book/";
    $collection=$c->{url}{books}."/$collection/";

    $$replacement=~s/\*upperlinks\*/$upperlink/;
    $$replacement=~s/\*book\*/$book/;
    $$replacement=~s/\*collection\*/$collection/;
    open (FILE,$file) || die "unable to read in $file";
    my $whole_file = <FILE>;               # 'slurp' mode
    close FILE;
    $whole_file=~s/(\<BODY.*?\>).*?(\<DIV.*CLASS=\"(NAVHEADER|BOOK)\")/$1$$replacement$2/s;
    open (FILE,">$file.tmp") || die "unable to open $file.tmp for write";
    print FILE $whole_file;               # 'slurp' mode
    close FILE;
    `mv $file.tmp $file`;
}

# perl -00pe    's/(\<BODY.*?\>).*?(\<DIV.*CLASS)/$1 TEST $2/s' test.test

#><BODY
#CLASS="chapter"
#BGCOLOR="#FFFFFF"
#TEXT="#000000"
#LINK="#0000FF"
#VLINK="#840084"
#ALINK="#0000FF"
#><DIV
#CLASS="NAVHEADER"

sub loop_through {
    my ($self) = @_;
    my $sqlstmt;
    $self->{stage}=~s/\D//g;
    if ($self->{stage} == 4){
	if ($self->{'live'}) {
	    $sqlstmt="select books.id,books.location,books_redo_log.book_id as done
                  from books left outer join books_redo_log on books.id = books_redo_log.book_id
                  and books_redo_log.stage =".$self->{stage};
	} else {
	    $sqlstmt="select id,file_location,user_email from books_pending where stage =".$self->{stage};
	}
    } else {
	if ($self->{'live'}) {
	    $sqlstmt="select books.id,books.location,books_redo_log.book_id as done
                  from books left outer join books_redo_log on books.id = books_redo_log.book_id
                  and books_redo_log.stage =".$self->{stage};
	} else {
	    $sqlstmt="select id,file_location,0 from books_pending where stage =".$self->{stage};
	}
    }
    return $sqlstmt;
}

sub directory {
    my ($self,$c,$directory) = @_;
    if ($directory){
	$directory=~s/^\///;
	if ($self->{'live'}) {
	    $directory = $c->{dir}{books}."/$directory";
	} else {
	    $directory = $c->{dir}{tempbooks}."/$directory";
	}
	$self->{'directory'}=$directory;
warn $self->{'directory'};
    }
    return $self->{'directory'};
}

sub book_name {
     my ($self,$directory) = @_;
     my $bookname;
     if ($directory){
	 if ($self->{'live'}) {
	     $bookname=substr($directory,rindex($directory,'/')+1);
	 } else {
	     $bookname='file';
	 }
	 $self->{'bookname'}=$bookname;
     }
     return $self->{'bookname'};
}

sub xml_file {
     my ($self,$directory) = @_;
     if ($self->{'live'}) {
	 return '../'.substr($directory,rindex($directory,'/')+1).'.xml';
     } else {
	 return 'file.xml';
     }
}

sub dsl_file {
    my ($self,$config) = @_;
    if ($self->{'live'}) {
	return $config->{scripts}{'live'}{'dsl'};
    } else {
	return $config->{scripts}{'pending'}{'dsl'};
    }
}

sub log_table {
    my ($self) = @_;
    if ($self->{'live'}) {
	return 'books_log';
    } else {
	return 'books_pending_log';
    }
}

sub mark_done{
     my ($self,$book_id,$c) = @_;
     if ($self->{'live'}) {
	 return "insert into books_redo_log (book_id,stage,logged_date) values ($book_id,".$self->{'stage'}.",now())";
     } else {
	 unlink $self->{'directory'}."/index.html" || warn "unable to unlink ".$self->{'directory'};
	 link $c->{files}{processing}."/stage".$self->stage.".html",$self->{'directory'}."/index.html" 
	     || warn "unable to link ".$c->{files}{processing}."/stage".$self->stage.".html to ".$self->{'directory'}."/index.html";
	 return "update books_pending set stage = ".$self->{stage}." where id=$book_id";
     }
}


1; 
