
package OmniTurtle::Text2XML;



use strict;
use FileHandle;
use OmniTurtle::SpecFile;
use Data::Dumper;

my $VERSION = '0.4';

our @ISA = qw(OmniTurtle::SpecFile);


sub new {
    my $pkg = shift;
    my $self;
    { my %hash; $self = bless(\%hash, $pkg); }

    # the options hash
    my $options = {};

    $self->{options} = $options;
    bless { $options },$self;

    # set default parameters in options hash
    %$options = (
		 debug        => 0,
		 xml_stylesheet     => '/css/docbookxml.css',
		 PARA_MATCH   => '(.*?)\n{2,}',
		);

    # load in options supplied to new()
    for (my $x = 0; $x <= $#_; $x += 2) {
	defined($_[($x + 1)]) or croak("new() called with odd number of option parameters - should be of the form option => value");
	$options->{lc($_[$x])} = $_[($x + 1)];
    }

    if ($options->{'spec'}){
	$self->spec_location($options->{'spec'});
    }

    return $self;
}

sub _load_spec_file{
    my $self=shift;
    $self->specfile($self->spec_location);
}

sub xml_location {
    my $self=shift;
    @_ ? $self->{options}->{xml} = shift            # modify attribute
       : $self->{options}->{xml};                   # retrieve attribute
}

sub spec_location {
    my $self=shift;
    if (@_) { 
	$self->{options}->{spec} = shift;
	$self->_load_spec_file;
    }
    return $self->{options}->{spec};
}

sub book_location {
    my $self=shift;
    @_ ? $self->{options}->{book} = shift            # modify attribute
       : $self->{options}->{book};                   # retrieve attribute
}

sub xml_stylesheet{
    my $self=shift;
    @_ ? $self->{options}->{xml_stylesheet} = shift            # modify attribute
       : $self->{options}->{xml_stylesheet};                   # retrieve attribute

}

sub _xml_header {
    my ($self,$fh)=@_;
    print $fh "<?xml version='1.0'?>\n";
    print $fh "<!DOCTYPE book PUBLIC \"-//OASIS//DTD DocBook XML V4.1.2//EN\"\n";
    print $fh "        \"http://www.oasis-open.org/docbook/xml/4.1.2/docbookx.dtd\">\n";
    print $fh "<?xml-stylesheet type=\"text/css\" href=\"".$self->xml_stylesheet."\"?>\n";
    print $fh "<book>\n";
    print $fh "<bookinfo>\n";
    print $fh "    <title>".$self->book_title."</title>\n";
    for (my $i=0;$i<=$self->num_sub_titles;$i++){
	 print $fh "    <subtitle>".$self->sub_title($i)."</subtitle>\n";
    }
    print $fh "    <author>\n";
    print $fh "        <firstname>".$self->author_first_name."</firstname>\n";
    print $fh "        <othername>".$self->author_other_name."</othername>\n" if ($self->author_other_name);
    print $fh "        <surname>".$self->author_last_name."</surname>\n";
    print $fh "    </author>\n";
    if ($self->copyright_year && $self->copyright_holder){
	print $fh "    <copyright>\n";
	print $fh "         <year>".$self->copyright_year."</year>\n";
	print $fh "         <holder>".$self->copyright_holder."</holder>\n";
	print $fh "    </copyright>\n";
    }
    for (my $i=0;$i<=$self->num_contribs;$i++){
	 print $fh "    <contrib>".$self->contrib($i)."</contrib>\n";
     }
    print $fh "</bookinfo>\n";
}

sub _chops {
     my ($self,$book)=@_;
     my $chop;
     if ($chop=$self->chop_before){
	 $$book=~s/^.*\Q$chop\E//sg;
     }
     if ($chop=$self->chop_after){
	 $$book=~s/\Q$chop\E.*$//sg;
     }
     for (my $i=0;$i<=$self->num_chops_between;$i++){
	 my ($from,$to)=$self->chop_between($i);
	 $$book=~s/\Q$from\E.*?\Q$to\E//s;
    }
}

sub escape {
    my ($self,$toencode)=@_;
    return undef unless defined($toencode);
    $toencode =~ s{&}{&amp;}gso;
    $toencode =~ s{<}{&lt;}gso;
    $toencode =~ s{>}{&gt;}gso;
    $toencode =~ s{"}{&quot;}gso; #";
    return $toencode;
}

sub transform {
    my $self=shift;
    local $/=undef;
    my $fh;

    return $self->errors if (!$self->isvalid);

    open(BOOK, $self->book_location) ||
	die "unable to open ".$self->book_location;
    my $book=<BOOK>;
    close (BOOK);
    $book=~s/\r//g;
    $fh = new FileHandle "> ".$self->xml_location;
    if (! defined $fh) {
	die "unable to open ".$self->xml_location;
    }

    $self->_xml_header($fh);
    $self->_chops(\$book);

    $book=~s/\r/ /g;
    for (my $c=0;$c <= $self->num_chapters ; $c++){
	my $regex=$self->_regex_value
	    ($self->match_text($self->chapter($c-1)),$self->match_text($self->chapter($c)),$self->match_text($self->chapter($c+1)));
	if ($book=~m/$regex/s){
	    my $chapter=$1;
	    my $chapter_title=$self->title_text($self->chapter($c));
	    if ($chapter=~m/\w/){
		print $fh "<chapter id=\"chap".($c+1)."\">\n";
		print $fh "<title>".$self->escape($chapter_title)."</title>\n";
		my $num_sections=$self->num_sections($c);
		if ($num_sections>=0){
		    for (my $s=0;$s <= $num_sections ; $s++){
			my $regex=$self->_regex_value
			    ($self->match_text($self->section($c,$s-1)),$self->match_text($self->section($c,$s)),$self->match_text($self->section($c,$s+1)));
			if ($chapter=~m/$regex/s){
			    my $section=$1;
			    my $section_title=$self->title_text($self->section($c,$s)) || $chapter;
			    print $fh "<section id=\"sect".($c+1)."-".($s+1)."\">\n";
			    print $fh "<title>".$self->escape($section_title)."</title>\n";
			    $self->_para($fh,$section);
			    print $fh "</section>\n";
			} else {
			    # SECTION REGEX FAILED
			    $self->_log_error("Failed to match section: ".$self->title_text($self->section($c,$s)));
			}
		    }
		} else {
		     $self->_para($fh,$chapter);
		}
	    } else {
		# CHAPTER REGEX MATCHED, BUT CHAPTER IS EMPTY
		$self->_log_error("$chapter_title is empty");
	    }
	    print $fh "</chapter>\n";
	} else {
	    # CHAPTER REGEX FAILED!
	    $self->_log_error("Failed to match chapter: ".$self->title_text($self->section($c)));
	}
    }
    print $fh "</book>\n";
    $fh->close;
}


sub _para {
    my ($self,$fh,$text) = @_;
    my $regex=$self->para_match;
    while ($text=~/$regex/sg) {
	my $para=$1;
	$para=~s/\n/ /g;
	if (my $para_text=$2){
	    $para_text=~s/\n/ /g;
	    print $fh "     <formalpara><title>".$self->escape($para)."</title>\n";
	    print $fh "        <para>".$self->escape($para_text)."</para>\n";
	    print $fh "     </formalpara>\n";
	} else {
	    if ($para=~m/\w/){
		print $fh "    <para>".$self->escape($para)."</para>\n";
	    }
	}
    }
}

sub _regex_value {
    my ($self,$prev_match,$cur_match,$next_match)=@_;
    my $regex;
    if (!$next_match){
	$regex="$cur_match(.*)";
    } elsif ($cur_match && $next_match) {
	$regex="$cur_match(.*)$next_match";
    } else {
	$regex="(.*)";
    }
}

1;
