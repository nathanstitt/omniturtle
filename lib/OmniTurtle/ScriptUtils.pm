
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
    my $url_base=$c->{url}{books};
    $file=~s/$c->{dir}{books}//;
    my ($new_header,$url,$link)=();
    my @links=split /\//,$file;
    my ($book,$collection)=($links[2],$links[1]);
    foreach (@links){
	next if ((!m/\w/) || (m/\.html$/)|| (m/\.tmp$/));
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


sub make_index_page {
    my ($self,$dir,$c) = @_;
    my ($list,$base)=();
    my ($new_header,$book,$collection)=$self->upperlinks($c->{dir}{books}."$dir/index.html",$c);
    undef $/;
    my $template=$c->{files}{index_template};
    open (FILE,$template) || die "can't open directory template $template";
    $template=<FILE>;  # yes I know I am stupidly reusing the same varible!  Leave me alone fools!
    close (FILE);
    opendir(DIR, $c->{dir}{books}."$dir") or die "can't opendir ".$c->{dir}{books}."/$dir: $!";
    ($base=$dir)=~s/$c->{dir}{books}//;
    while (defined(my $file = readdir(DIR))) {
	if ((-d $c->{dir}{books}."$dir/$file") && ($file!~m/$c->{ignoredirs}/)){
	    $list.="<dt><a HREF=\"$file/\">";
	    $file=~s/_/ /g;
	    $list.="$file</a></dt>\n";
	}
    }
    closedir(DIR);
    if ($list) {
	$template=~s/\*toc\*/$list/;
    } else {
	$template=~s/\*toc\*//;
    }
    $new_header='' if (!$new_header);
    $template=~s/\*upperlinks\*/$new_header/;
    if ($collection=~m/index.html/){
	$template=~s/\*collection\*/$c->{url}{books}/;
	$collection = "Books";
    } else {
	$template=~s/\*collection\*/$collection/;
	$collection=~s/_/ /g;
    }
    $template=~s/\*title\*/$collection/g;
    open (FILE,">".$c->{dir}{books}."$dir/index.html.tmp")  || die "can't open directory index $dir/index.html.tmp";
    print FILE $template;
    close FILE;
    my $command=$c->{dir}{books}."$dir/index.html.tmp ".$c->{dir}{books}."$dir/index.html";
    `mv $command`;
    unlink 'index.html.tmp' || die "can't unlink index.html.tmp";
}

sub make_index_pages {
    my ($self,$file,$c) = @_;
    my ($dir,$base)=();
    $dir=$c->{dir}{books}.'/';
    $file=~s/$dir//;
    my @links=split /\//,$file;
    foreach my $url (@links){
	next if ($url=~m/\.html$/);
	$base.="/$url";
	$self->make_index_page($base,$c);
    }
    $self->make_index_page('',$c);
}

sub make_html_links {
    my ($self,$file,$template,$c) = @_;
    my $replacement=$$template;
    undef $/;
    my ($upperlink,$book,$collection) = $self->upperlinks($file,$c);
    $book=$c->{url}{books}."/$collection/$book/";
    $collection=$c->{url}{books}."/$collection/";
    $replacement=~s/\*upperlinks\*/$upperlink/;
    $replacement=~s/\*book\*/$book/;
    $replacement=~s/\*collection\*/$collection/;
    open (FILE,$file) || die "unable to read in $file";
    my $whole_file = <FILE>;               # 'slurp' mode
    close FILE;
    $whole_file=~s/(\<BODY.*?\>).*?(\<DIV.*CLASS=\"(NAVHEADER|BOOK)\")/$1$replacement$2/s;
    open (FILE,">$file.tmp") || die "unable to open $file.tmp for write";
    print FILE $whole_file;               # 'slurp' mode
    close FILE;
    `mv $file.tmp $file`;

    substr($file,rindex($file,'/'))='';
    substr($file,rindex($file,'/'))='';
    $self->make_index_pages($file,$c);
}

sub loop_through {
    my ($self) = @_;
    my $sqlstmt;
    $self->{stage}=~s/\D//g;
    if ($self->{'live'}) {
	$sqlstmt="select books.id,books.location,books.redo as done from books where redo = ".$self->{stage};
    } else {
	$sqlstmt="select id,file_location,user_email from books_pending where stage =".$self->{stage};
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
	 return "update books set redo = ".($self->{'stage'}+1)." where id = $book_id";
     } else {
	 unlink $self->{'directory'}."/index.html" || warn "unable to unlink ".$self->{'directory'};
	 link $c->{files}{processing}."/stage".$self->stage.".html",$self->{'directory'}."/index.html" 
	     || warn "unable to link ".$c->{files}{processing}."/stage".$self->stage.".html to ".$self->{'directory'}."/index.html";
	 return "update books_pending set stage = ".($self->{stage}+1)." where id=$book_id";
     }
}


1;
