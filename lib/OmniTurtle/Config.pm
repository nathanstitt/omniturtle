package OmniTurtle::Config;
use strict;
use vars qw(%c);

my $base='/home/nas/omniturtle';
%c = 
    (
     dir => {
             tempbooks	 => "$base/html/books/working",
             img	 => "$base/images",
	     conf	 => "$base/conf",
	     templates   => "$base/templates",
	     compile_to  => "$base/compiled-templates",
            },
     user => {
	      uid   => 1000,
	      gid   => 1000,
	      login => 'nas',
	     },
     url => {
             books	=> '/books',
	     tempbooks	=> '/books/working',
             img	=> "/images",
            },
     color => {
               hint   => "#777777",
               warn   => "#990066",
               normal => "#000000",
              },
     files => {
	       processing => "$base/html/books/generic-pages",
	      },
     run   =>  "$base/run",
     dsl   =>  "$base/conf/omniturtle.dsl",

);


1;
