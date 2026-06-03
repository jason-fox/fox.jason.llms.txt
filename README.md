# llms.txt Plugin for DITA-OT

[![license](https://img.shields.io/github/license/jason-fox/fox.jason.llms.txt.svg)](http://www.apache.org/licenses/LICENSE-2.0)
[![DITA-OT 4.2](https://img.shields.io/badge/DITA--OT-4.2-green.svg)](http://www.dita-ot.org/4.2)

This is a [DITA-OT Plug-in](https://www.dita-ot.org/plugins) which creates a set of output files suitable for use with LLMs (Large Language Models), following the [/llms.txt specification](https://llmstxt.org).

The transform is an extension of the existing DITA-OT markdown plug-in (`org.lwdita`) and creates:
- A well-formatted `llms.txt` file containing the TOC of the map, automatically enriched with `<shortdesc>` elements.
- A consolidated `llms-full.txt` containing the full concatenated markdown content of all the referenced topics in map order.

### Sample `llms.txt` File

```markdown
# Project Name

> A brief description of the project and its purpose.

# LLM Text Plug-in

-   [abstract](topic0.md) - This is the short description for the abstract.
-   LLM Text
    -   [topic 1](topic1.md) - This is the short description for topic 1.
    -   [topic 2](topic2.md)
```

<details>
<summary><strong>Table of Contents</strong></summary>

-   [Install](#install)
    -   [Installing DITA-OT](#installing-dita-ot)
    -   [Installing the Plug-in](#installing-the-plug-in)
-   [Usage](#usage)
    -   [Creating an llms.txt Project out of existing DITA content](#creating-an-llmstxt-project-out-of-existing-dita-content)
    -   [Parameter Reference](#parameter-reference)
-   [Contribute](#contribute)
-   [License](#license)

</details>

## Install

The llms.txt Plug-in for DITA-OT has been tested against [DITA-OT 4.x](http://www.dita-ot.org/download). It is recommended that you upgrade to the latest version.

### Installing DITA-OT

<a href="https://www.dita-ot.org"><img src="https://www.dita-ot.org/images/dita-ot-logo.svg" align="right" width="55" height="55"></a>

The llms.txt Plug-in for DITA-OT is a plug-in for the DITA Open Toolkit.

-   Full installation instructions for downloading DITA-OT can be found
    [here](https://www.dita-ot.org/4.0/topics/installing-client.html).

### Installing the Plug-in

-   Run the plug-in installation command:

```console
dita install https://github.com/jason-fox/fox.jason.llm.txt/archive/master.zip
```

---

## Usage

Like any other transform, when invoked directly, the llms.txt transform requires an input document.

### Creating an llms.txt Project out of existing DITA content

To create the files for an llms.txt project, use the `llms.txt` transform, set the `--input` parameter to point to a `*.ditamap` file:

```console
PATH_TO_DITA_OT/bin/dita -f llms.txt \
   -i document.ditamap --args.llms.template /sample/header.txt
```

### Parameter Reference

-   `args.llms.template` - Specifies a template `.txt` file to prepend to the generated `llms.txt` file (typically contains the project header description).

## License

[Apache 2.0](LICENSE) © 2026 Jason Fox
