<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY % html "IGNORE">
<![%html;[
<!ENTITY % print "IGNORE">
<!ENTITY docbook.dsl SYSTEM "/usr/lib/sgml/stylesheet/dsssl/docbook/nwalsh/html/docbook.dsl" CDATA dsssl>
]]>
<!ENTITY % print "INCLUDE">
<![%print;[
<!ENTITY docbook.dsl SYSTEM "/usr/lib/sgml/stylesheet/dsssl/docbook/nwalsh/print/docbook.dsl" CDATA dsssl>
]]>
]>

<style-sheet>

<style-specification id="print" use="docbook">
<style-specification-body> 


;; http://www.oreilly.com/people/staff/crism/dsssl/orastyle/index.html
;; http://csgrs6k1.uwaterloo.ca/~dmg/dsssl/tutorial/tutorial.html

;; ==============================
;; customize the print stylesheet
;; ==============================

(define %author-othername-in-middle%
  ;; Author OTHERNAME appears between FIRSTNAME and SURNAME?
  #t)


;;======================================
;;Margins
;;======================================

(define %chapter-autolabel% 
  ;; REFENTRY chapter-autolabel
  ;; PURP Are chapters enumerated?
  ;; DESC
  ;; If true, chapters will be enumerated.
  ;; /DESC
  ;; AUTHOR N/A
  ;; /REFENTRY
  #f)

(define %two-side% 
  ;; REFENTRY two-side
  ;; PURP Is two-sided output being produced?
  ;; DESC                                    
  ;; If '%two-side%' is true, headers and footers are alternated
  ;; so that the "outer" and "inner" headers will be correctly
  ;; placed in the bound document.
  ;; /DESC
  ;; AUTHOR N/A
  ;; /REFENTRY
  #f)

(define %footer-margin% 
  ;; REFENTRY footer-margin
  ;; PURP Height of footer margin
  ;; DESC
  ;; The '%footer-margin%' parameter specifies the height
  ;; of the footer margin
  ;; of the page.  Note that this setting is relative to the physical page,
  ;; not the writing direction.
  ;; /DESC
  ;; /REFENTRY
  2pi)

(define %header-margin%
  ;; REFENTRY header-margin
  ;; PURP Height of header margin
  ;; DESC
  ;; The '%header-margin%' parameter specifies the heigth
  ;; of the header margin
  ;; of the page.  Note that this setting is relative to the physical page,
  ;; not the writing direction.
  ;; /DESC
  ;; /REFENTRY
  (if (equal? %visual-acuity% "large-type") 
      5.5pi 
      2pi))

(define %left-right-margin% 6pi)

(define %body-start-indent%
  ;; Default indent of body text
  0pi)

;;How big is the left margin? (relative to physical page)
(define %left-margin% 8pi) ;white-paper-column

;;How big is the right margin? (relative to physical page)
(define %right-margin% 8pi) ;white-paper-column

;;How big do you want the margin at the top?
(define %top-margin%
(if (equal? %visual-acuity% "large-type")
      7.5pi
      4pi))




;;How big do you want the margin at the bottom?
(define %bottom-margin% (if (equal? %visual-acuity% "large-type")
      7.5pi 
      4pi))


(declare-characteristic preserve-sdata?
  ;; this is necessary because right now jadetex does not understand
  ;; symbolic entities, whereas things work well with numeric entities.
  "UNREGISTERED::James Clark//Characteristic::preserve-sdata?"
  #f)

(define %generate-article-toc%
  ;; Should a Table of Contents be produced for Articles?
  #t)

(define (toc-depth nd)
  2)

(define %generate-article-titlepage-on-separate-page%
  ;; Should the article title page be on a separate page?
  #f)

(define %section-autolabel%
  ;; Are sections enumerated?
  #f)

(define %footnote-ulinks%
  ;; Generate footnotes for ULinks?
  #f)

(define %bop-footnotes%
  ;; Make "bottom-of-page" footnotes?
  #t)



(define %para-indent-firstpara%
  ;; First line start-indent for the first paragraph
  0pt)

(define %para-indent%
  ;; First line start-indent for paragraphs (other than the first)
  0pt)

(define %block-start-indent%
  ;; Extra start-indent for block-elements
  0pt)

(define formal-object-float
  ;; Do formal objects float?
  #t)

(define %hyphenation%
  ;; Allow automatic hyphenation?
  #t)

(define %admon-graphics%
  ;; Use graphics in admonitions?
  #f)

</style-specification-body>
</style-specification>


<!--
;; ===================================================
;; customize the html stylesheet; borrowed from Cygnus
;; at http://sourceware.cygnus.com/ (cygnus-both.dsl)
;; ===================================================
-->
<style-specification id="html" use="docbook">
<style-specification-body> 
;;=========================
;;    HTML Attributes
;;=========================

;;Use a CSS stylesheet?
;;Which one? Should work on 
;;this one soon
(define %stylesheet% 
        "/css/books.css")

(define %author-othername-in-middle%
  ;; Author OTHERNAME appears between FIRSTNAME and SURNAME?
  #t)


(define %root-filename%
  ;; The filename of the root HTML document (e.g, "index").
  "index")

(define %chapter-autolabel% 
  ;; REFENTRY chapter-autolabel
  ;; PURP Are chapters enumerated?
  ;; DESC
  ;; If true, chapters will be enumerated.
  ;; /DESC
  ;; AUTHOR N/A
  ;; /REFENTRY
  #f)


;;Should there be a link to the legalnotice?
(define %generate-legalnotice-link%
  #t)

;;What attributes should be hung off 
;;of 'body'?
(define %body-attr%
(list
   (list "BGCOLOR" "#FFFFFF")
   (list "TEXT" "#000000")
   (list "LINK" "#0000FF")
   (list "VLINK" "#840084")
   (list "ALINK" "#0000FF")))






;;Use element ids as filenames?
(define %use-id-as-filename%
 #t)

;;Default extension for filenames?
(define %html-ext% ".html")

;;========================
;;Title Pages for Books
;;=======================

(define (book-titlepage-recto-elements)
  (list (normalize "title")
    (normalize "subtitle")
    (normalize "corpauthor")
    (normalize "authorgroup")
    (normalize "author")
    (normalize "orgname")
    (normalize "graphic")
    (normalize "copyright")
    (normalize "legalnotice")
    (normalize "releaseinfo")
    (normalize "othercredit")
    (normalize "contrib")
    (normalize "publisher")
    (normalize "isbn")))

;;========================
;;Title Pages for Articles
;;========================

;;Should Articles have a TOC?
(define %generate-article-toc% #t)

;;Which elements should appear 
;;on title page?
(define (article-titlepage-recto-elements)
  (list (normalize "title")
    (normalize "subtitle")
        (normalize "authorgroup")
        (normalize "copyright")
        (normalize "legalnotice")
	(normalize "publisher")
	(normalize "othercredit")
	(normalize "contrib")
        (normalize "abstract")))

;;How should elements on title page look?
(mode article-titlepage-recto-mode

;;Author name is too big - change it!
(element author
    (let ((author-name  (author-string))
      (author-affil (select-elements (children (current-node)) 
                     (normalize "affiliation"))))
      (make sequence      
    (make element gi: "H4"
attributes: (list (list "CLASS" (gi)))
          (make element gi: "A"
attributes: (list (list "NAME" (element-id)))
            (literal author-name)))
    (process-node-list author-affil))))





;;Address?
(element address 
    (make sequence
      (make element gi: "DIV"
attributes: (list (list "CLASS" (gi)))
            (process-children))))





;;Get rid of spam-producing "mailto" links
;;and get rid of email indentation  
(element email
    (make sequence
      (make element gi: "DIV"
attributes: (list (list "CLASS" (gi)))
            (process-children))))

;;Point Abstract to custom table function 
;;(See $dcm-abstract-object$ below. For default
;;use $semiformal-object$
(element abstract
    (make element gi: "DIV"
($dcm-abstract-object$)))

  (element (abstract title) (empty-sosofo))

;;Handle ISBN
(element isbn
  (make sequence
    (make element gi: "SPAN"
attributes: (list (list "CLASS" (gi))))
    (literal "ISBN")
    (process-children)
    (make empty-element gi: "BR")))

;;Handle Publisher
(element publisher
  (make sequence
    (make element gi: "P"
attributes: (list (list "CLASS" (gi)))
      (literal "Published By:")
      (process-children))))

;;subtitle sizing
(element subtitle 
  (make element gi: "H4"
attributes: (list (list "CLASS" (gi)))
        (process-children-trim))))


;;(define %html-header-tags% 
;;  '(
;;    ("META" ("name" "keywords")
;;      ("CONTENT" KeyWords))
;;    ("META" ("NAME" "Description") 
;;     ("CONTENT" Description))
;;))

(define %html-pubid% "-//W3C//DTD HTML 4.0 Transitional//EN")

;;(define ($html-body-start$)
;;      (literal "CUSTOM_HTML_HEADER"))



;;=================
;;    INLINES
;;=================

;Define my own series of fonts for various elements
(element application ($mono-seq$))
(element command ($bold-seq$))
(element filename ($mono-seq$))
(element function ($mono-seq$))
(element guibutton ($bold-seq$))
(element guiicon ($bold-seq$))
(element guilabel ($bold-mono-seq$))
(element guimenu ($bold-seq$))
(element guimenuitem ($bold-seq$))
(element guisubmenu ($bold-seq$))
(element hardware ($bold-mono-seq$))
(element keycap ($bold-seq$))
(element literal ($mono-seq$))
(element parameter ($italic-mono-seq$))
(element prompt ($mono-seq$))
(element symbol ($charseq$))
(element emphasis ($italic-seq$))


;;====================
;; General Formatting
;;====================

;;Formal Paras are ugly by default!
;;Make the title run in - otherwise 
;;you should use a sect!

(element formalpara
  (make element gi: "DIV"
attributes: (list
             (list "CLASS" (gi)))
    (make element gi: "P"
(process-children))))

;;This is the old one (element (formalpara title) ($lowtitle$ 5))
(element (formalpara title) 
  (make element gi: "B"
($runinhead$)))

;;make captions come after objects in the list
(define ($object-titles-after$)
  (list (normalize "figure")))


;;Literal Elements

;;Indent Literal layouts?
(define %indent-literallayout-lines% #f)

;;Indent Programlistings?
(define %indent-programlisting-lines%
#f)

;;Number lines in Programlistings?
(define %number-programlisting-lines%
#f)

;;Should verbatim items be 'shaded' with a table?
(define %shade-verbatim% #t)

;;Define shade-verbatim attributes
(define ($shade-verbatim-attr$)
 (list
  (list "BORDER" "0")
  (list "BGCOLOR" "#E0E0E0")
  (list "WIDTH" ($table-width$))))

;;===================
;;    Entities
;;===================

;;Netscape doesn't handle trademark 
;;entity right at all!! Get rid of it.
;;Make a TM in a superscipt font.

(element trademark
  (make sequence
    (process-children)
    (make element gi: "sup"
(literal "TM"))))


;;===================
;; New Definitions
;;==================

(define ($dcm-abstract-object$)
   (make element gi: "TABLE"
attributes: '(("BORDER" "0")
                      ("BGCOLOR" "#E0E0E0")
                      ("WIDTH" "50%")
                      ("CELLSPACING" "0")
                      ("CELLPADDING" "0")
                      ("ALIGN" "CENTER"))
        (make element gi: "TR"
(make element gi: "TD"
attributes: '(("VALIGN" "TOP"))
                    (make element gi: "B"
(literal "Abstract"))))
        (make element gi: "TR"
(make element gi: "TD"
attributes: '(("VALIGN" "TOP"))
                    (process-children)))))

;;Redefine Titlepage Separator on Articles

(define (article-titlepage-separator side)
  (make empty-element gi: "HR"
attributes: '(("WIDTH" "75%")
                 ("ALIGN" "CENTER")
                 ("COLOR" "#000000")
                 ("SIZE" "1"))))




(define (chunk-element-list)
  (list (normalize "preface")
    (normalize "chapter")
    (normalize "appendix") 
    (normalize "article")
    (normalize "glossary")
    (normalize "bibliography")
    (normalize "index")
    (normalize "colophon")
    (normalize "setindex")
    (normalize "reference")
    (normalize "refentry")
    (normalize "part")
    (normalize "sect1") 
    (normalize "section") 
    (normalize "book") ;; just in case nothing else matches...
(normalize "set")  ;; sets are definitely chunks...
))



(mode article-titlepage-recto-mode

 (element contrib
  ;; print out with othercredit information; for translators, etc.
  (make sequence
    (make element gi: "SPAN"
          attributes: (list (list "CLASS" (gi)))
          (process-children))))

 (element othercredit
  ;; print out othercredit information; for translators, etc.
  (let ((author-name  (author-string))
        (author-contrib (select-elements (children (current-node))
                                          (normalize "contrib"))))
    (make element gi: "P"
         attributes: (list (list "CLASS" (gi)))
         (make element gi: "B"  
              (literal author-name)
              (literal " - "))
         (process-node-list author-contrib))))
)

(define (article-title nd)
  (let* ((artchild  (children nd))
         (artheader (select-elements artchild (normalize "artheader")))
         (artinfo   (select-elements artchild (normalize "articleinfo")))
         (ahdr (if (node-list-empty? artheader)
                   artinfo
                   artheader))
         (ahtitles  (select-elements (children ahdr)
                                     (normalize "title")))
         (artitles  (select-elements artchild (normalize "title")))
         (titles    (if (node-list-empty? artitles)
                        ahtitles
                        artitles)))
    (if (node-list-empty? titles)
        ""
        (node-list-first titles))))

(define (default-footer-nav-tbl elemnode prev next prevsib nextsib)

  (let ((r1? (or (not (node-list-empty? prev))
		 (not (node-list-empty? next))
		 (nav-home? elemnode)))
	(r2? (or (not (node-list-empty? prev))
		 (not (node-list-empty? next))
		 (nav-up? elemnode)))
	(r1-sosofo 
	 (make element gi: "TR"
			 (make element gi: "TD"
			       attributes: (list
					    (list "WIDTH" "33%")
					    (list "ALIGN" "left")
					    (list "VALIGN" "top"))
			       (element-title-sosofo prev)
			       (make empty-element gi: "BR")
			       (if (node-list-empty? prev)
				   (make entity-ref name: "nbsp")
				   (make element gi: "A"
					 attributes: (list
						      (list "HREF" (href-to
								    prev)))
					 (gentext-nav-prev prev))))
			 (make element gi: "TD"
			       attributes: (list
					    (list "WIDTH" "34%")
					    (list "ALIGN" "center")
					    (list "VALIGN" "top"))
			       (make element gi: "A"
					 attributes: (list
						      (list "HREF" "/"))
					  (make sequence (literal "Site Home")))
			       (make entity-ref name: "nbsp")
			       (make entity-ref name: "nbsp")
			       (make entity-ref name: "nbsp")
			       (make element gi: "A"
					 attributes: (list
						      (list "HREF" "index.html"))
					  (make sequence (literal "TOC")))
			       (make entity-ref name: "nbsp")
			       (make empty-element gi: "BR")
			       (make sequence (literal "Download Book As:"))
			       (make empty-element gi: "BR")
			       (make element gi: "A"
					 attributes: (list
						      (list "HREF" pdf_file_name))
					  (make sequence (literal "PDF")))
			       (make entity-ref name: "nbsp")
			       (make entity-ref name: "nbsp")
			       (make entity-ref name: "nbsp")
			       (make element gi: "A"
					 attributes: (list
						      (list "HREF" xml_file_name))
					  (make sequence (literal "Docbook XML"))
					  
					  ))
			 (make element gi: "TD"
			       attributes: (list
					    (list "WIDTH" "33%")
					    (list "ALIGN" "right")
					    (list "VALIGN" "top"))
			       (element-title-sosofo next)
			       (make empty-element gi: "BR")
			       (if (node-list-empty? next)
				   (make entity-ref name: "nbsp")
				   (make element gi: "A"
					 attributes: (list
						      (list "HREF" (href-to
								    next)))
					 (gentext-nav-next next))))))
	(r2-sosofo (make element gi: "TR"
			 (make element gi: "TD"
			       attributes: (list
					    (list "WIDTH" "33%")
					    (list "ALIGN" "left")
					    (list "VALIGN" "top"))
			       
				   (make entity-ref name: "nbsp")
				   )
			 (make element gi: "TD"
			       attributes: (list
					    (list "WIDTH" "34%")
					    (list "ALIGN" "center")
					    (list "VALIGN" "top"))
			       (if (nav-up? elemnode)
				   (nav-up elemnode)
				   (make entity-ref name: "nbsp")))
			 (make element gi: "TD"
			       attributes: (list
					    (list "WIDTH" "33%")
					    (list "ALIGN" "right")
					    (list "VALIGN" "top"))
			       
				   (make entity-ref name: "nbsp")
				   ))))
    (if (or r1? r2?)
	(make element gi: "DIV"
	      attributes: '(("CLASS" "NAVFOOTER"))
	  (make empty-element gi: "HR"
		attributes: (list
			     (list "ALIGN" "LEFT") 
			     (list "WIDTH" %gentext-nav-tblwidth%)))
	  (make element gi: "TABLE"
		attributes: (list
			     (list "WIDTH" %gentext-nav-tblwidth%)
			     (list "BORDER" "0")
			     (list "CELLPADDING" "0")
			     (list "CELLSPACING" "0"))
		(if r1? r1-sosofo (empty-sosofo))
		(if r2? r2-sosofo (empty-sosofo))))
	(empty-sosofo))))


(define (default-header-nav-tbl-noff elemnode prev next prevsib nextsib)
  (let* ((r1? (nav-banner? elemnode))
	 (r1-sosofo (make element gi: "TR"
			  (make element gi: "TH"
				attributes: (list
					     (list "COLSPAN" "3")
					     (list "ALIGN" "center"))
				(nav-banner elemnode))))
	 (r2? (or (not (node-list-empty? prev))
		  (not (node-list-empty? next))
		  (nav-context? elemnode)))
	 (r2-sosofo (make element gi: "TR"
			  (make element gi: "TD"
				attributes: (list
					     (list "WIDTH" "15%")
					     (list "ALIGN" "left")
					     (list "VALIGN" "bottom"))
				(if (node-list-empty? prev)
				    (make entity-ref name: "nbsp")
				    (make element gi: "A"
					  attributes: (list
						       (list "HREF" 
							     (href-to 
							      prev)))
					  (gentext-nav-prev prev)))
				(make empty-element gi: "BR")
				(element-title-sosofo prev))
			  (make element gi: "TD"
				attributes: (list
					     (list "WIDTH" "70%")
					     (list "ALIGN" "center")
					     (list "VALIGN" "bottom"))
				(nav-context elemnode))
			  (make element gi: "TD"
				attributes: (list
					     (list "WIDTH" "15%")
					     (list "ALIGN" "right")
					     (list "VALIGN" "bottom"))
				(if (node-list-empty? next)
				    (make entity-ref name: "nbsp")
				    (make element gi: "A"
					  attributes: (list
						       (list "HREF" 
							     (href-to
							      next)))
					  (gentext-nav-next next)))
				(make empty-element gi: "BR")
				(element-title-sosofo next)))))
    (if (or r1? r2?)
	(make element gi: "DIV"
	      attributes: '(("CLASS" "NAVHEADER"))
	  (make element gi: "TABLE"
		attributes: (list
			     (list "WIDTH" %gentext-nav-tblwidth%)
			     (list "BORDER" "0")
			     (list "CELLPADDING" "0")
			     (list "CELLSPACING" "0"))
		(if r1? r1-sosofo (empty-sosofo))
		(if r2? r2-sosofo (empty-sosofo)))
	  (make empty-element gi: "HR"
		attributes: (list
			     (list "ALIGN" "LEFT")
			     (list "WIDTH" %gentext-nav-tblwidth%))))
	(empty-sosofo))))


</style-specification-body>
</style-specification>

<external-specification id="docbook" document="docbook.dsl">

</style-sheet>

