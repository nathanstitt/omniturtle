#!/usr/bin/perl

use strict;

use lib "/mnt/var/www/lib";
use OmniTurtle::Text2XML;

my $t=new OmniTurtle::Text2XML
    ( 'spec' => '/home/nas/guttenburg/template.spec',
      'book' => '/home/nas/guttenburg/books/theraven.txt',
      'xml'  => '/home/nas/guttenburg/books/hamlet2.xml',
    );


print $t->xml_location."\n";

print $t->para_match."\n";

$t->transform;


print $t->errors;
