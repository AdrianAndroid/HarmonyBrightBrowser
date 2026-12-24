# Third-Party Notices

HarmonyBrightBrowser integrates the Aira Browser Community HarmonyOS client from
https://github.com/mason173/aira-browser/tree/5e75a7fb752bfb2c1f9246c89f1af5eec53e9e9f.
The notices below cover the components included in this distribution. The upstream Rust ad-block adapter
declares `LicenseRef-Proprietary` in its Cargo manifest and is excluded from this distribution.

The root `LICENSE` covers Aira-authored source code unless a file or directory states different terms. Third-party
components retain their own licenses and notices.

## Included Source And Generated Runtime Components

- **curl 8.7.1** is distributed under the curl license. The license is at
  `AiraBrowser/entry/src/main/cpp/third_party/curl/COPYING`.
- **Mbed TLS 3.6.2** is available under Apache-2.0 OR GPL-2.0-or-later. The bundled license text is at
  `AiraBrowser/entry/src/main/cpp/third_party/mbedtls/LICENSE`.
- **Mozilla Readability 0.6.0** is distributed under Apache-2.0. Source provenance and license are under
  `third_party/mozilla-readability/`.
- **StackSwipe** deck geometry and physics are ported under MIT from
  https://github.com/SoxiaLiSA/StackSwipe (pinned commit `829894591cd0040b02aff7d2fa2f6bfc365f12de`).
  Provenance, the ported formula mapping, and the MIT license text are at
  `docs/research/stack-swipe-deck-port.md`. The upstream repository declares MIT in its README and
  does not ship a separate license file.
- **Mermaid 12.4.1** (MIT) renders diagrams in Markdown previews. The unmodified browser bundle and license from the
  `mermaid@12.4.1` npm package are shipped as `mermaid.min.js` and `mermaid-LICENSE.txt` in the HarmonyOS raw resources.
- **Gravity UI 2.20.0 icons** are distributed under MIT. The license is at
  `resources/icon-sources/aira/vendor/gravity-ui/2.20.0/LICENSE`.
- **Tabler Icons 3.46.0 outline SVGs and the Aira Operational Icon font** are distributed under MIT. The generated font
  keeps Aira's existing semantic IDs and code points for runtime compatibility. Current source SVGs are Tabler-based and
  live under the historical path `resources/icon-sources/aira/vendor/lucide/aira-operational-icons/`. The license is at
  `resources/icon-sources/aira/vendor/lucide/aira-operational-icons/LICENSE`.
- HarmonyOS and AGConnect packages are declared in `AiraBrowser/oh-package.json5` and remain subject to their publishers'
  terms.

## Icon Compatibility Metadata

The Aira icon catalog preserves its historical app resource family names, semantic IDs, and code-point mapping so
existing ArkTS consumers and packaged font loading remain stable. The source SVGs and generated font are the Tabler-based
set described above and are distributed under the Tabler MIT notice.

This notice is informational and does not replace any third-party license text.
