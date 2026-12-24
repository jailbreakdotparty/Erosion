<div align="center">
  <br>
  <a href="https://jailbreak.party/discord"><img src="https://github.com/jailbreakdotparty/Erosion/blob/main/PreviewIcon.png?raw=true" alt="App Icon" width="150"></a>
  <br>
  <h1>Erosion</h1>
  <p>iOS customization toolbox using the <a href="https://github.com/forcequitOS/worse_query">worse_query</a> and <a href="https://github.com/rooootdev/blobswap">blobswap</a> sandbox escapes.</p>
  <p>Supports iOS 18.0 - 27.x (likely to change).</p>
  <a href="https://github.com/jailbreakdotparty/Erosion/releases/latest"><img alt="GitHub Downloads (all assets, all releases)" src="https://img.shields.io/github/downloads/jailbreakdotparty/Erosion/total?style=flat-square&color=CF7D46"></a>
  <a href="https://github.com/jailbreakdotparty/Erosion/stargazers"> <img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/jailbreakdotparty/erosion?style=flat-square&color=%23FFD300"></a> 
  <a href="https://jailbreak.party/discord"><img alt="Discord" src="https://img.shields.io/discord/1349128546072793218?style=flat-square&logo=discord&logoColor=FFFFFF&color=5865F2"></a> 
  <a href="https://jailbreak.party"><img alt="Static Badge" src="https://img.shields.io/badge/jailbreak.party-blue?style=flat-square&label=%20&color=3868DB"></a>
</div>

> [!WARNING]
> **Please create a backup of your device before usage!** Version support is subject to change (as blobswap is a 0day and will be patched in the near future), so stay on your current version if you want to keep using this tool.

### Supported Versions & Tweaks
>[!NOTE]
>If your version doesn't show up on this list, your device is not supported. **Do not ask us to change that!** Erosion relies on sandbox escapes that are rare to come by, so it is *impossible* to extend it unless another exploit releases publicly.

| OS Version | MobileGestalt/Config | Library | PosterBoard/Dialer |
| - | - | - | - |
| iOS 18.0 - 18.7.x | No | No | Yes |
| iOS 26.0 - 26.7.x | No | Yes | Yes |
| iOS 27.0 - 27.2.1/27.3db1 | Yes | Yes | Yes |
| iOS 27.3+ | No | Yes | Yes |

**`worse_query` was patched in iOS/iPadOS 27.3 beta 2 (24C5049d).**

### FAQ
1. **Why is the app telling me that it's not working?** You sideloaded Erosion incorrectly. Please use an Apple ID method of sideloading or a certificate that supports App Groups properly.
2. **Where can I get dialer themes and custom wallpapers?** Check out https://cowabun.ga/wallpapers for these features.

### Credits
- [lunginspector](https://github.com/lunginspector) - Primary developer and maintainer.
- [forcequit](https://github.com/forcequitOS) - worse_query sandbox escape and container enumeration strategy.
- [0xjohnny](https://github.com/0xjohnnydev) - worse_query sandbox escape.
- [Skadz](https://github.com/skadz108) - Exploit implementation, backend functions, and project maintainer.
- [rooootdev](https://github.com/rooootdev) - blobswap sandbox escape, various backend components.
- [lostfnm](https://github.com/lostfnm) - Discovered the blobswap sandbox escape.
- [neonmodder123](https://github.com/neonmodder123) - Developed WebView respring method.
