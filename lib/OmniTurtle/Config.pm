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
	     docroot     => "$base/html",
	     books       => "$base/html/books",
            },
     user => {
	      uid   => 1000,
	      gid   => 1000,
	      login => 'nas',
	     },
     url => {
	     css        => '/css/books.css',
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
	       default_header => "$base/templates/books/default-header.html",
	       index_template => "$base/templates/books/dir-index.html",
	      },
     run   =>  "$base/run",
     dsl   =>  "$base/conf/omniturtle.dsl",
     scripts => {
		 pending =>  {
			      dsl => "$base/conf/pending.dsl",
			     },
		 live => {
			  dsl => "$base/conf/live.dsl",
			 },
		},
     ignoredirs => '(\.|\.\.|working|generic-pages|^\.)',
);


1;
