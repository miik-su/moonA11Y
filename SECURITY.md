# Security

Do not place secrets in public reports. For a security issue contact the
maintainer privately through GitHub; open an issue without exploit details to
request a private channel if needed. No response SLA is promised.

Treat arbitrary HTML as hostile input. See docs/limitations.md for limits and
upstream parser allocation boundaries. No HTML or JavaScript is executed and
no network request is made by the analyzer. Rules supplied by applications are
trusted executable code. CLI creates new output files exclusively.
