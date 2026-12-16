# Run ruby _scripts/build_cv.rb after editing cv.html. Requires Nokogiri and XeLaTeX (TeX Live).
require "nokogiri"
require "erb"
require "tmpdir"
require "fileutils"

def tex(text)
  text.strip.gsub(/[&%$#_{}]/) { |char| "\\#{char}" }
end

def label(node, selector)
  tex(node.at_css(selector).text)
end

def linked(node)
  if (a = node.at_css("a"))
    tex(node.text).sub(tex(a.text)) { "\\href{#{a['href']}}{#{tex(a.text)}}" }
  else
    tex(node.text)
  end
end

root = File.expand_path("..", __dir__)
cv = Nokogiri::HTML5.fragment(File.read(File.join(root, "cv.html")).split(/^---$/, 3).last)
email = cv.at_css('a[href^="mailto:"]')
source = ERB.new(DATA.read, trim_mode: "-").result(binding)
Dir.mktmpdir do |dir|
  File.write(File.join(dir, "cv.tex"), source)
  # The second pass resolves the PDF bookmarks and page labels.
  2.times do
    system("xelatex", "-no-shell-escape", "-interaction=nonstopmode", "-halt-on-error", "cv.tex",
           chdir: dir, exception: true)
  end
  log = File.read(File.join(dir, "cv.log"))
  abort "Review CV pagination before replacing the PDF" unless
    log.include?("(2 pages)") && !log.match?(/Overfull|Missing character/)
  FileUtils.cp(File.join(dir, "cv.pdf"), File.join(root, "assets/Stephen-Wood-CV.pdf"))
end

__END__
\documentclass[letterpaper,10pt]{article}
\usepackage[hmargin=0.73in,top=0.60in,bottom=0.78in,footskip=24pt]{geometry}
\usepackage{fontspec,xcolor,enumitem,fancyhdr,hyperref}
\setmainfont{SourceSans3-Regular.otf}[BoldFont=SourceSans3-Semibold.otf,ItalicFont=SourceSans3-RegularIt.otf]
\newfontfamily\display{texgyrepagella-regular.otf}
\definecolor{pine}{HTML}{285943}
\definecolor{ink}{HTML}{202B26}
\definecolor{muted}{HTML}{505E57}
\definecolor{line}{HTML}{BCCDC3}
\hypersetup{pdftitle={Stephen Wood — Curriculum Vitae},pdfauthor={Stephen Wood},colorlinks,urlcolor=pine}
\pagestyle{fancy}
\fancyhf{}
\renewcommand{\headrulewidth}{0pt}
\renewcommand{\footrule}{\color{line}\hrule height 0.4pt\vskip 5pt}
\fancyfoot[L]{\color{muted}\small Stephen Wood \quad · \quad Curriculum Vitae}
\fancyfoot[R]{\color{pine}\small \thepage\enspace / \enspace 2}
\setlength{\parindent}{0pt}
\setlist[itemize]{nosep,leftmargin=12pt,label=\textcolor{pine}{\textbullet}}
\newcommand{\heading}[1]{\par\vspace{12pt}\pdfbookmark[1]{#1}{section.\arabic{section}}\stepcounter{section}%
  {\color{pine}\display\fontsize{16}{19}\selectfont #1\par}
  \vspace{4pt}{\color{line}\hrule}\vspace{6pt}}
\newcommand{\role}[2]{{\fontsize{11.8}{13}\selectfont\bfseries #1}\hfill{\color{pine}#2}\par}
\begin{document}
\flushbottom\raggedright\color{ink}
\fontsize{10}{11.7}\selectfont
\begin{minipage}[c]{0.65\linewidth}
  {\display\fontsize{30}{34}\selectfont <%= label(cv,'.cv-header .eyebrow') %>\par}\vspace{4pt}
  {\color{pine}\addfontfeatures{LetterSpace=12}\small CURRICULUM\quad VITAE}
\end{minipage}\hfill
\begin{minipage}[c]{0.3\linewidth}
  \raggedleft
  \href{<%= email['href'] %>}{<%= tex(email.text) %>}\\
  \href{https://stephenwood.net/}{stephenwood.net}
\end{minipage}
<% %w[experience education].each do |id| -%>
\heading{<%= label(cv,"##{id} h2") %>}
<% entries = cv.css("##{id} .entry") -%>
<% entries.each do |job| -%>
<% if id == 'education' -%>
\role{<%= label(job,'h3') %> {\normalfont\color{muted}\small\quad <%= label(job,'.org') %>}}{<%= label(job,'.date') %>}
<% else -%>
\role{<%= label(job,'h3') %>}{<%= label(job,'.date') %>}
{\color{muted}<%= label(job,'.org') %>\par}
<% end -%>
<% job.css('p:not(.org)').each do |p| -%>
<%= linked(p) %>\par
<% end -%>
<% unless job.css('li').empty? -%>
\begin{itemize}
<% job.css('li').each do |item| -%>
\item <%= tex(item.text) %>
<% end -%>
\end{itemize}
<% end -%>
<% unless job == entries.last -%>
\vspace{6pt plus 3fill}
<% end -%>
<% end -%>
<% if id == 'experience' -%>
\newpage
<% end -%>
<% end -%>
\fontsize{10.5}{13.7}\selectfont
\heading{Peer-reviewed publications}
<% cv.css('.pub').each do |paper| -%>
<% title = paper.at_css('.pub-title'); authors = title.xpath('preceding-sibling::node()').map(&:text).join.strip -%>
<% author = label(paper, 'strong'); doi = paper.at_css('a')['href'] -%>
{\display\fontsize{11.7}{14.3}\selectfont <%= tex(title.text) %>\par}
<%= tex(authors).sub(author) { "\\textbf{#{author}}" } %>\par
{\color{muted}<%= label(paper,'.pub-meta').delete_suffix(' · DOI') %> \quad
\href{<%= doi %>}{doi:<%= doi.delete_prefix('https://doi.org/') %>}}\par
\vspace{4pt plus 2fill}
<% end -%>
\heading{Teaching experience}
<% cv.css('.teaching-group').each do |school| -%>
\role{<%= tex(school.at_css('h3').children.first.text) %>}{<%= label(school,'.org').delete('()') %>}
\vspace{3pt}
<% school.css('li').each do |row| -%>
<% kind, course, term, hours = row.text.split(', '); -%>
\makebox[72pt][l]{\color{muted}<%= tex(term) %>}\makebox[77pt][l]{<%= tex(kind) %>}<%= tex(course) %>\hfill <%= tex(hours.delete_suffix(' instruction')) %>\par
<% end -%>
\vspace{5pt plus 1fill}
<% end -%>
\end{document}
