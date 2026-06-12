<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:f="f"
                version="2.0"
                exclude-result-prefixes="xs f">

  <xsl:import href="plugin:org.lwdita:xsl/dita2markdown.xsl"/>

  <xsl:output method="text" encoding="UTF-8"/>

  <!-- Path to the output directory where the markdown files are generated -->
  <xsl:param name="OUTDIR"/>
  <xsl:param name="OUTEXT" select="'.md'"/>
  <xsl:param name="TEMPLATE"/>

  <!-- Helper to get a file URI from a system path -->
  <xsl:function name="f:file-uri" as="xs:string">
    <xsl:param name="path" as="xs:string"/>
    <xsl:variable name="normalized" select="replace(replace($path, '\\', '/'), ' ', '%20')"/>
    <xsl:choose>
      <xsl:when test="starts-with($normalized, 'file:')">
        <xsl:value-of select="$normalized"/>
      </xsl:when>
      <xsl:when test="starts-with($normalized, '/')">
        <xsl:value-of select="concat('file:', $normalized)"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="concat('file:/', $normalized)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!-- Helper to get a filename without path and extension -->
  <xsl:function name="f:get-filename-without-ext" as="xs:string">
    <xsl:param name="path" as="xs:string"/>
    <xsl:value-of select="replace(tokenize($path, '[/\\]')[last()], '\.md$', '')"/>
  </xsl:function>

  <!-- Helper to rewrite links to satisfy them locally -->
  <xsl:function name="f:rewrite-url" as="xs:string">
    <xsl:param name="url" as="xs:string"/>
    <xsl:choose>
      <xsl:when test="starts-with($url, 'http://') or starts-with($url, 'https://') or starts-with($url, 'mailto:') or starts-with($url, '#')">
        <xsl:value-of select="$url"/>
      </xsl:when>
      <xsl:when test="contains($url, '.md')">
        <xsl:choose>
          <xsl:when test="contains($url, '#')">
            <xsl:value-of select="concat('#', substring-after($url, '#'))"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="concat('#', f:get-filename-without-ext($url))"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$url"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <!-- Helper to find all markdown links and rewrite them -->
  <xsl:function name="f:rewrite-links" as="xs:string">
    <xsl:param name="text" as="xs:string"/>
    <xsl:variable name="result">
      <xsl:analyze-string select="$text" regex="\[([^\]]+)\]\(([^)]+)\)">
        <xsl:matching-substring>
          <xsl:variable name="link-text" select="regex-group(1)"/>
          <xsl:variable name="url" select="regex-group(2)"/>
          <xsl:value-of select="concat('[', $link-text, '](', f:rewrite-url($url), ')')"/>
        </xsl:matching-substring>
        <xsl:non-matching-substring>
          <xsl:value-of select="."/>
        </xsl:non-matching-substring>
      </xsl:analyze-string>
    </xsl:variable>
    <xsl:value-of select="$result"/>
  </xsl:function>

  <!-- Helper to shift a markdown header line by a shift amount -->
  <xsl:function name="f:shift-header" as="xs:string">
    <xsl:param name="line" as="xs:string"/>
    <xsl:param name="shift-amount" as="xs:integer"/>
    <xsl:choose>
      <xsl:when test="matches($line, '^(#{1,6})\s+(.*)$')">
        <xsl:variable name="header-hashes" select="replace($line, '^(#{1,6})\s+.*$', '$1')"/>
        <xsl:variable name="header-text" select="replace($line, '^(#{1,6})\s+(.*)$', '$2')"/>
        <xsl:variable name="new-hashes-count" select="string-length($header-hashes) + $shift-amount"/>
        <xsl:variable name="new-hashes" select="string-join(for $i in 1 to $new-hashes-count return '#', '')"/>
        <xsl:value-of select="concat($new-hashes, ' ', $header-text)"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$line"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xsl:template match="/">
    <!-- 1. Prepend TEMPLATE if specified (excluding TOC) -->
    <xsl:if test="normalize-space($TEMPLATE) != ''">
      <xsl:variable name="templateUri" select="f:file-uri($TEMPLATE)"/>
      <xsl:if test="unparsed-text-available($templateUri)">
        <xsl:value-of select="unparsed-text($templateUri)"/>
        <xsl:text>&#xa;&#xa;</xsl:text>
      </xsl:if>
    </xsl:if>

    <!-- 2. Output the contents of each topicref in map order -->
    <xsl:apply-templates select="descendant::*[contains(@class, ' map/topicref ')]
                                            [not(@toc = 'no')]
                                            [not(@processing-role = 'resource-only')]"/>
  </xsl:template>

  <xsl:template match="*[contains(@class, ' map/topicref ')]">
    <xsl:variable name="href" select="normalize-space(@href)"/>
    <xsl:if test="$href != '' and not(@scope = 'external')">
      <!-- Resolve filename -->
      <xsl:variable name="filename">
        <xsl:choose>
          <xsl:when test="@copy-to and not(contains(@chunk, 'to-content')) and 
                          (not(@format) or @format = 'dita' or @format = 'ditamap')">
            <xsl:call-template name="replace-extension">
              <xsl:with-param name="filename" select="@copy-to"/>
              <xsl:with-param name="extension" select="$OUTEXT"/>
            </xsl:call-template>
          </xsl:when>
          <xsl:otherwise>
            <xsl:call-template name="replace-extension">
              <xsl:with-param name="filename" select="@href"/>
              <xsl:with-param name="extension" select="$OUTEXT"/>
            </xsl:call-template>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:variable>

      <!-- Absolute URL to the generated markdown file -->
      <xsl:variable name="fileUri" select="f:file-uri(concat($OUTDIR, '/', $filename))"/>

      <xsl:if test="unparsed-text-available($fileUri)">
        <!-- Horizontal rule separator -->
        <xsl:text>&#xa;---&#xa;&#xa;</xsl:text>
        
        <!-- Inject anchor link for the topic -->
        <xsl:variable name="anchorId" select="replace($filename, '\.md$', '')"/>
        <xsl:text>&lt;a id="</xsl:text>
        <xsl:value-of select="$anchorId"/>
        <xsl:text>"&gt;&lt;/a&gt;&#xa;&#xa;</xsl:text>
        
        <!-- Process and print shifted and rewritten lines -->
        <xsl:variable name="shiftAmount" select="1 + count(ancestor::*[contains(@class, ' map/topicref ')])"/>
        <xsl:variable name="fileContent" select="unparsed-text($fileUri)"/>
        <xsl:variable name="lines" select="tokenize($fileContent, '\r?\n')"/>
        
        <xsl:call-template name="process-lines">
          <xsl:with-param name="lines" select="$lines"/>
          <xsl:with-param name="index" select="1"/>
          <xsl:with-param name="in-code-block" select="false()"/>
          <xsl:with-param name="shift-amount" select="$shiftAmount"/>
        </xsl:call-template>
      </xsl:if>
    </xsl:if>
  </xsl:template>

  <!-- Recursive line processor to handle code blocks, shift headers and rewrite links -->
  <xsl:template name="process-lines">
    <xsl:param name="lines" as="xs:string*"/>
    <xsl:param name="index" as="xs:integer"/>
    <xsl:param name="in-code-block" as="xs:boolean"/>
    <xsl:param name="shift-amount" as="xs:integer"/>

    <xsl:if test="$index &lt;= count($lines)">
      <xsl:variable name="line" select="$lines[$index]"/>
      
      <!-- Check if this line toggles code block state -->
      <xsl:variable name="toggles" select="matches($line, '^\s*(```|~~~)')"/>
      <xsl:variable name="next-in-code" select="if ($toggles) then not($in-code-block) else $in-code-block"/>

      <xsl:variable name="processed-line">
        <xsl:choose>
          <xsl:when test="$in-code-block or $toggles">
            <xsl:value-of select="$line"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:variable name="shifted" select="f:shift-header($line, $shift-amount)"/>
            <xsl:value-of select="f:rewrite-links($shifted)"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:variable>

      <xsl:value-of select="$processed-line"/>
      <xsl:text>&#xa;</xsl:text>

      <xsl:call-template name="process-lines">
        <xsl:with-param name="lines" select="$lines"/>
        <xsl:with-param name="index" select="$index + 1"/>
        <xsl:with-param name="in-code-block" select="$next-in-code"/>
        <xsl:with-param name="shift-amount" select="$shift-amount"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
