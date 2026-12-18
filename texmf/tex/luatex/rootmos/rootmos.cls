\ProvidesClass{rootmos}[2026/05/12 v0.0.2 rootmos' document class]

\RequirePackage{etoolbox}

\newtoggle{@debugcite}
\DeclareOption{debugcite}{%
  \toggletrue{@debugcite}
}

\newtoggle{@debuglayout}
\DeclareOption{debuglayout}{%
  \toggletrue{@debuglayout}
}

\newtoggle{@debug}%
\DeclareOption{debug}{%
  \toggletrue{@debugcite}
  \toggletrue{@debuglayout}
}

\newtoggle{@notes}
\DeclareOption{notes}{%
  \toggletrue{@notes}
}

\newtoggle{@nomargin}
\DeclareOption{nomargin}{%
  \toggletrue{@nomargin}
}

\newtoggle{@apacite}
\DeclareOption{apacite}{%
  \toggletrue{@apacite}
}

\newtoggle{@apa}
\DeclareOption{apa}{%
  \toggletrue{@apacite}
  \toggletrue{@apa}
}

\newtoggle{@noenglish}
\DeclareOption{noenglish}{%
  \toggletrue{@noenglish}
}

\newtoggle{@swedish}
\DeclareOption{swedish}{%
  \toggletrue{@swedish}
}

\newtoggle{@toc}
\DeclareOption{toc}{%
  \toggletrue{@toc}
}

\newtoggle{@mdu}
\DeclareOption{mdu}{%
  \toggletrue{@swedish}
  \toggletrue{@apacite}
  \toggletrue{@apa}
  \toggletrue{@toc}
  \toggletrue{@mdu}
}

\DeclareOption{notoc}{%
  \togglefalse{@toc}
}

\newtoggle{@notme}
\DeclareOption{notme}{%
  \toggletrue{@notme}
}

\newtoggle{@fancy}
\DeclareOption{fancy}{%
  \toggletrue{@fancy}
}

\newtoggle{@informal}
\DeclareOption{formal}{%
  \togglefalse{@informal}
}
\DeclareOption{informal}{%
  \toggletrue{@informal}
}
\newtoggle{@noabbrev}
\DeclareOption{noabbrev}{%
  \toggletrue{@noabbrev}
}

\newtoggle{@noindentfirst}
\DeclareOption{noindentfirst}{%
  \toggletrue{@noindentfirst}
}

\ProcessOptions\relax

\directlua{require("rootmos").setup()}

\RequirePackage[\jobtype]{ifdraft}

% the inverse of the indentfirst package: https://www.ctan.org/pkg/indentfirst
\NewDocumentCommand{\@NoIndentFirst}{}{%
  \let\@afterindenttrue\@afterindentfalse%
  \@afterindentfalse%
}

\iftoggle{@apa}{%
  \ifdraft{%
    \@NoIndentFirst{}%
  }{%
    \iftoggle{@noindentfirst}{\@NoIndentFirst}{}%
  }%
}{%
  \@NoIndentFirst{}%
}

\iftoggle{@mdu}{%
  \ifdraft{% draft
    \LoadClass[a4paper,doc,draft]{apa7}
    \setcounter{secnumdepth}{3}
  }{% final
    \LoadClass[a4paper,stu,final]{apa7}
    \renewcommand{\baselinestretch}{1.5}
  }%
}{% not @mdu
  \iftoggle{@apa}{% @apa
    \LoadClass[a4paper,doc,\jobtype]{apa7}
  }{% not @apa
    \LoadClass[a4paper,11pt,\jobtype]{article}
  }
}

\RequirePackage{geometry}
\geometry{a4paper}

\newlength{\nomargin}
\setlength{\nomargin}{7mm}
\iftoggle{@nomargin}{
  \ifdraft{
    \geometry{margin=\nomargin, hmargin={\nomargin,\dimexpr\marginparsep+\marginparwidth+\nomargin}}
  }{
    \geometry{margin=\nomargin}
  }
}{
  \geometry{margin=20mm}
}

\iftoggle{@debuglayout}{%
  \geometry{showframe}
  \usepackage[type=alledges]{fgruler}
  \usepackage{layout}
}

\iftoggle{@swedish}{%
  \usepackage[swedish]{babel}
}{% not @swedish
  \usepackage[english]{babel}
}%

\usepackage{hyperref}
\hypersetup{final}

\usepackage{amsmath}
\usepackage{amssymb}
\usepackage{mathtools}

\usepackage{verbatim}

\usepackage[\jobtype,obeyDraft,textsize=tiny,\iftoggle{@swedish}{swedish}{english},tickmarkheight=1mm]{todonotes}
\NewDocumentCommand{\todof}{O{} m}{%
    \todo[inline,noinlinepar,size=normalsize,#1,inlinewidth=\textwidth-1.7em]{#2}% TODO
}
%\NewDocumentCommand{\todoi}{O{} m}{%
    %\ifhmode\hfill\break\fi%
    %\todo[inline,noinlinepar,size=normalsize,#1]{#2}%
    %\ifhmode\vspace{-\parskip}\par\noindent\fi\ignorespaces%
%}

\iftoggle{@apacite}{%
  \usepackage[style=apa,backend=biber,useprefix=true]{biblatex}
  \input{rootmos-cite-apa.tex}
}{% not @apa
  \usepackage[style=numeric,backend=biber,useprefix=true]{biblatex}
  \input{rootmos-cite.tex}
}
\directlua{require("rootmos-cite").setup()}

\addbibresources
\input{rootmos-skeleton.tex}

% https://tex.stackexchange.com/a/588446
\usepackage{xpatch}
\xpretobibmacro{doi+url}{\printfield{isbn}}{}{}

% TODO biblatex urlstyle?
\urlstyle{tt}

\iftoggle{@mdu}{
  \ifdraft{
    \usepackage[style=american,strict=true,autopunct]{csquotes}
  }{
    \usepackage[style=swedish,strict=true,autopunct]{csquotes}
  }
}{
  \usepackage[style=american,strict=true,autopunct]{csquotes}
}
\SetBlockThreshold{0}
\SetCiteCommand{\pc}

\DeclareAutoPunct{.,?!}
\renewcommand{\mktextquote}[6]{#1#2#4#5#3#6}

\NewDocumentCommand{\q}{m}{\textquote{\ignorespaces#1\unskip}}
\NewDocumentCommand{\qo}{m}{\textquote{\ignorespaces#1\unskip}}
\NewDocumentCommand{\qi}{m}{\textquote{\ignorespaces#1\unskip}}

\usepackage[inline]{enumitem}
\setlist{noitemsep,topsep=0.1\baselineskip}

\iftoggle{@notes}{
  \setlength{\parindent}{0pt}
  \setlength{\parskip}{0.4\baselineskip}
}

\def\rootmos@email{\url{me@rootmos.\iftoggle{@swedish}{se}{io}}}
\def\mdu@email{\url{gbm26001@student.mdu.se}}

\AtBeginDocument{%
  \renewcommand*{\thefootnote}{\fnsymbol{footnote}}%
  \setcounter{footnote}{1}%
}

\ifdraft{}{\AtBeginDocument{\maketitle}}

\iftoggle{@notme}{}{%
  \IfFileExists{./me.tex}{\input{./me.tex}}{%
    \author{Gustav Behm\footnote{\rootmos@email\iftoggle{@mdu}{, \mdu@email}{}}}
    \iftoggle{@apa}{\iftoggle{@mdu}{}{\affiliation{\,}}}{}
  }
}

\iftoggle{@apa}{
  \ifdraft{\abstract{\,}}{}
  \ifundef{\@shorttitle}{\shorttitle{\@FigureOutShortTitle{\@title}}}{}
}{
  \NewDocumentCommand{\shorttitle}{m}{}
}

\iftoggle{@mdu}{
  \IfFileExists{./course.tex}{\input{./course.tex}}{}
}

\iftoggle{@toc}{
  \ifdraft{}{\AtBeginDocument{\tableofcontents}}
}

\def\@meta{%
  \renewcommand*{\thefootnote}{}%
  \directlua{require("rootmos").print_meta()}%
}

\ifdraft{
  \AtBeginDocument{\@meta}
}{
  \iftoggle{@mdu}{
    \note{\@meta}
  }{
    \AtBeginDocument{\@meta}
  }
}

\AtBeginDocument{%
  \renewcommand*{\thefootnote}{\arabic{footnote}}%
  \setcounter{footnote}{0}%
}

\input{rootmos-candy.tex}

\AtEndDocument{%
  \ifdraft{%
    \iftoggle{@debugcite}{\nocite{*}}{}%
    \clearpage%
  }{}%
  \printbibliography[notcategory=skeleton,notkeyword=secondary]%
  \iftoggle{@mdu}{}{
    \printbibliography[keyword=secondary,title={\iftoggle{@swedish}{Indirekta referenser}{Secondary references}}]%
  }
  \ifdraft{\printbibliography[category=skeleton,title={\iftoggle{@swedish}{Skelettreferenser}{Skeleton references}}]}{}%
  \ifdraft{\listoftodos}{}%
}

\iftoggle{@debuglayout}{%
  \AtEndDocument{\clearpage\layout{}}
}{}
