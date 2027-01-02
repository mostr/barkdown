# Changelog

## [0.4.0](https://github.com/mostr/barkdown/compare/v0.3.0...v0.4.0) (2027-01-02)


### Features

* calmer Mermaid diagrams, with three themes ([#45](https://github.com/mostr/barkdown/issues/45)) ([7f22924](https://github.com/mostr/barkdown/commit/7f229247e2b808d178ef0ddd3762db0af500dfff))
* draw callouts, and add a skill for writing briefs ([#43](https://github.com/mostr/barkdown/issues/43)) ([63f77bb](https://github.com/mostr/barkdown/commit/63f77bb081b67e96b57a6a7ed809e3d440aa846b))
* make and edit tables without writing their Markdown ([#44](https://github.com/mostr/barkdown/issues/44)) ([4d342b0](https://github.com/mostr/barkdown/commit/4d342b08724cac6b69aa6e638ad0445f992d8dfc))

## [0.3.0](https://github.com/mostr/barkdown/compare/v0.2.0...v0.3.0) (2026-12-30)


### Features

* add a scrollbar to long documents ([#29](https://github.com/mostr/barkdown/issues/29)) ([c6e56f6](https://github.com/mostr/barkdown/commit/c6e56f6cb572d2c25db6e47043bea7fa6329237b))
* add About and a check for updates ([#30](https://github.com/mostr/barkdown/issues/30)) ([e7c65e9](https://github.com/mostr/barkdown/commit/e7c65e94daa71d9964995d9820dd7d25e4e67938))


### Performance Improvements

* do less for each key, reload and link definition ([#27](https://github.com/mostr/barkdown/issues/27)) ([ac8bc15](https://github.com/mostr/barkdown/commit/ac8bc15af88f0b7f8a2919fe074478066a18b108))
* keep positions relative to their block ([#22](https://github.com/mostr/barkdown/issues/22)) ([956dc26](https://github.com/mostr/barkdown/commit/956dc26addb3ac99cd82e043f04459fafd3f9dbc))
* look up link definitions instead of parsing all of the text ([#23](https://github.com/mostr/barkdown/issues/23)) ([d3e9e14](https://github.com/mostr/barkdown/commit/d3e9e14df65877e24f37c5032b69e82e56168051))
* parse only the places that a reload or Replace All changes ([#25](https://github.com/mostr/barkdown/issues/25)) ([91884df](https://github.com/mostr/barkdown/commit/91884df640f80e0f29c253a8492d72282a7e23bf))

## [0.2.0](https://github.com/mostr/barkdown/compare/v0.1.0...v0.2.0) (2026-12-29)


### ⚠ BREAKING CHANGES

* double-click to write while reading, Esc to go back ([#19](https://github.com/mostr/barkdown/issues/19))
* without a `mode` line in the config, opened files start in reading mode. `mode = edit` brings the old way back.

### Features

* double-click to write while reading, Esc to go back ([#19](https://github.com/mostr/barkdown/issues/19)) ([3c9665e](https://github.com/mostr/barkdown/commit/3c9665e07845a752d41ff73c5ae8b19eb4093c0e))
* draw Mermaid diagrams ([863dbb9](https://github.com/mostr/barkdown/commit/863dbb985f27472d7a9e71044b17ba4f6b6bd19f))
* give code blocks a language and colour their code ([#12](https://github.com/mostr/barkdown/issues/12)) ([c4960f3](https://github.com/mostr/barkdown/commit/c4960f38be60e4795da738aba6e0088fcde1d147))
* open blank pages ready to write and files ready to read ([#9](https://github.com/mostr/barkdown/issues/9)) ([19023ce](https://github.com/mostr/barkdown/commit/19023ceed3141b2cfeb7fe6ccea06f4e0d07476a)), refs [#6](https://github.com/mostr/barkdown/issues/6)


### Bug Fixes

* close a code block only with a fence as long as its opening one ([#16](https://github.com/mostr/barkdown/issues/16)) ([a2777a3](https://github.com/mostr/barkdown/commit/a2777a37b2f79d85e8a7730a6ced952a9a8c927c)), refs [#13](https://github.com/mostr/barkdown/issues/13)
* leave an unclosed code block alone when it is clicked ([#15](https://github.com/mostr/barkdown/issues/15)) ([733ca25](https://github.com/mostr/barkdown/commit/733ca252eb308ba2023871cacbfa908713ac6d7a)), refs [#14](https://github.com/mostr/barkdown/issues/14)


### Performance Improvements

* draw only the blocks near the visible part of the page ([#11](https://github.com/mostr/barkdown/issues/11)) ([15d3e65](https://github.com/mostr/barkdown/commit/15d3e652d094848dd8850e16e9883056d29b7757))
* read only the text around an edit again ([#18](https://github.com/mostr/barkdown/issues/18)) ([4d86603](https://github.com/mostr/barkdown/commit/4d866036ce2b946f341d438b1a0b67073cc0ae11)), refs [#17](https://github.com/mostr/barkdown/issues/17)
