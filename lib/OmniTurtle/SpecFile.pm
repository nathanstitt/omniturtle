
##########################################################################################
# A ripper program for the Project Guttenburg Etexts.
#
# Takes the etext and with the help of a spec file converts it to docbook xml, and then
# to .tex, .dvi, .ps, and .pdf.
#
# Copyright 2000, Nathan Stitt.  All rights reserved.
# It may be used and modified freely under the either the GPL or Artistic Licenses,
# Accordingly, you may modify this module as you wish, but if you redistribute a
# modified version, I request that this copyright notice remain attached to the
# file, along with a note listing the modifications you have made.
##########################################################################################
# namespace
package OmniTurtle::SpecFile;


use strict;
use OmniTurtle::ParseConfig;

my $VERSION = '0.4';

sub new {
    my $pkg = shift;
    my $self; { my %hash; $self = bless(\%hash, $pkg); }

    # the options hash
    my $options = {};
    $self->{options} = $options;
    # set default parameters in options hash
    %$options = (
		 debug        => 0,
		 useragent    => 'OmniTurtle.com Mirror Tool',
		 'PARA_MATCH'   => '(.*?)\n{2,}',
		);
    # load in options supplied to new()
    for (my $x = 0; $x <= $#_; $x += 2) {
	defined($_[($x + 1)]) or die ("new() called with odd number of option parameters - should be of the form option => value");
	$options->{lc($_[$x])} = $_[($x + 1)];
    }
    if ($self->{'options'}->{'specfile'}){
	$self->specfile($self->{'options'}->{'specfile'});
    }
    return $self;
}


sub specfile {
    my $self = shift;
    if (@_) {
	$self->{'filename'} = shift;

	my $conf = new OmniTurte::ParseConfig($self->{'filename'});
	if (!$conf){
	    die "unable to open config file: ".$self->{'filename'};
	}
	# load it into %mainconf
	%{$self->{'config'}} = $conf->getall;
    } else {
	return $self->{'config'};
    }
}

sub para_match {
    my $self=shift;
    @_ ? $self->{'options'}->{'PARA_MATCH'} = shift            # modify attribute
	: $self->{'options'}->{'PARA_MATCH'};                  # retrieve attribute
}
sub _check_valid {
    my ($self,$check,$error)=@_;
    if ((!$self->$check) && (!$self->{reported}->{$check})){
	push (@{$self->{'errors'}},$error);
	$self->{reported}->{$check}=1;
    }
}

sub isvalid {
    my $self=shift;
    $self->_check_valid('book_title','Book Title');
    $self->_check_valid('author_first_name','Author First Name');
    $self->_check_valid('author_last_name','Author Last Name');
    $self->_check_valid('license','Book License');
    $self->_check_valid('num_chapters','No Chapters');
warn $#{$self->{'errors'}};
warn  scalar (@{$self->{'errors'}});
    if (scalar (@{$self->{'errors'}})){

 #   if ($#{$self->{'errors'}}>0){
	return;
    } else {
	return 1;
    }
}

sub _log_error {
    my ($self,$error)=@_;
    if ($error){
	push (@{$self->{'errors'}},$error);
    }
}

sub errors {
    my $self=shift;
    return @{$self->{'errors'}};
}


sub book_title {
    my $self=shift;
    @_ ? $self->{config}->{TITLE} = shift            # modify attribute
       : $self->{config}->{TITLE};                   # retrieve attribute
}

sub author_first_name {
    my $self=shift;
    @_ ? $self->{config}->{AUTHOR}[0]{FIRST_NAME} = shift            # modify attribute
       : $self->{config}->{AUTHOR}[0]{FIRST_NAME};                   # retrieve attribute  
}

sub author_other_name {
    my $self=shift;
    @_ ? $self->{config}->{AUTHOR}[0]{OTHER_NAME} = shift            # modify attribute
       : $self->{config}->{AUTHOR}[0]{OTHER_NAME};                   # retrieve attribute  
}

sub author_last_name {
    my $self=shift;
    @_ ? $self->{config}->{AUTHOR}[0]{LAST_NAME} = shift            # modify attribute
       : $self->{config}->{AUTHOR}[0]{LAST_NAME};                   # retrieve attribute  
}

sub copyright_year {
    my $self=shift;
    @_ ? $self->{config}->{COPYRIGHT}[0]{YEAR} = shift            # modify attribute
       : $self->{config}->{COPYRIGHT}[0]{YEAR};                   # retrieve attribute  
}

sub copyright_holder {
    my $self=shift;
    @_ ? $self->{config}->{COPYRIGHT}[0]{HOLDER} = shift            # modify attribute
       : $self->{config}->{COPYRIGHT}[0]{HOLDER};                   # retrieve attribute  
}



sub license {
    my $self=shift;
    @_ ? $self->{config}->{LICENSE} = shift            # modify attribute
       : $self->{config}->{LICENSE};                   # retrieve attribute
}

sub num_chapters {
    my $self=shift;
    return $#{$self->{config}->{'BOOK_TEXT'}[0]{CHAPTER}};
}

sub chapter {
    my $self=shift;
    return $self->{config}->{'BOOK_TEXT'}[0]{CHAPTER}[shift];
}

sub num_sections {
    my $self=shift;
    return $#{$self->{config}->{'BOOK_TEXT'}[0]{CHAPTER}[shift]{SECTION}};
}

sub section {
    my $self=shift;
    return $self->{config}->{'BOOK_TEXT'}[0]{CHAPTER}[shift]{SECTION}[shift];
}

sub match_text {
    my ($self,$section)=@_;
    return $section->{'MATCH'};
}

sub title_text {
    my ($self,$section)=@_;
    if ($section->{'TITLE'}){
	return $section->{'TITLE'};
    } else {
	return $section->{'MATCH'};
    }
}

sub num_sub_titles{
    my $self=shift;
    if (ref($self->{config}->{SUBTITLE}) eq "ARRAY") { 
	return $#{$self->{config}->{SUBTITLE}};
    } else {
	if ($self->{config}->{SUBTITLE}) {
	    return 0;
	} else {
	    return -1;
	}
    }
}

sub sub_title{
    my $self=shift;
    if (ref($self->{config}->{SUBTITLE}) eq "ARRAY") { 
	return $self->{config}->{SUBTITLE}[shift];
    } else {
	return $self->{config}->{SUBTITLE};
    }
}

sub num_contribs {
    my $self=shift;
    if (ref($self->{config}->{CONTRIB}) eq "ARRAY") {
	return $#{$self->{config}->{CONTRIB}};
    } else {
	if ($self->{config}->{CONTRIB}) {
	    return 0;
	} else {
	    return -1;
	}
    }
}

sub contrib {
    my $self=shift;
    if (ref($self->{config}->{CONTRIB}) eq "ARRAY") { 
	return $self->{config}->{CONTRIB}[shift];
    } else {
	return $self->{config}->{CONTRIB};
    }
}


sub chop_before {
    my $self=shift;
    if (ref($self->{config}->{CHOP_BEFORE}) eq "ARRAY") { 
	return $self->{config}->{CHOP_BEFORE}[0];
    } else {
	return $self->{config}->{CHOP_BEFORE};
    }
}

sub chop_after {
    my $self=shift;
    if (ref($self->{config}->{CHOP_AFTER}) eq "ARRAY") { 
	return $self->{config}->{CHOP_AFTER}[0];
    } else {
	return $self->{config}->{CHOP_AFTER};
    }
}

sub num_chops_between {
    my $self=shift;
    my $num_chops = $#{$self->{config}->{'CHOP_BETWEEN'}[0]{TEXT}};
    if ($num_chops <= 1){
	$num_chops-=1;
    } else {
	$num_chops=$num_chops/2;
    }
    return $num_chops;
}

sub chop_between {
    my ($self,$chop)=@_;
    return ($self->{config}->{'CHOP_BETWEEN'}[0]{TEXT}[$chop],$self->{config}->{'CHOP_BETWEEN'}[0]{TEXT}[$chop+1]);
}


1; 
