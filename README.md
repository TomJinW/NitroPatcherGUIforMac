# NitroPatcherGUIforMac

下载地址：https://github.com/TomJinW/NitroPatcherGUIforMac/releases

![alt text](readmepics/img0.png "Sample")

## 概要

- 基于 SwiftUI 的 macOS 版 [Xzonn/NitroPatcher](https://github.com/Xzonn/NitroPatcher) 。原生支持 Intel 和 Apple Silicon 的 Mac，系统要求 macOS Ventura 13.0 或更高。

- 本 App 为界面外壳，核心功能由 [NitroPatcherCli](https://github.com/Xzonn/NitroPatcher/tree/master/NitroPatcherCli) 实现。

- 本 App 包含完整的 macOS 版 NitroPatcherCli 可执行程序，不需要安装 .net SDK。因为包括完整 .net 运行时的关系，App 体积偏大。

## 编译方法

- 运行 _buildNitroPatcherCli.command，这将会克隆 [Xzonn/NitroPatcher](https://github.com/Xzonn/NitroPatcher) ，编译 x86_64 与 arm64 的 NitroPatcherCli ，制作 Universal Binary，最后会使用正确的 entitlement 进行 codesign。

    - 需要安装 [Xcode](https://apps.apple.com/us/app/xcode/id497799835?mt=12) 。
    - 需要安装 [.NET SDK](https://dotnet.microsoft.com/en-us/download)，具体版本请参考 [Xzonn/NitroPatcher](https://github.com/Xzonn/NitroPatcher)。
    - 如果只是为了本机运行，不用于 notarize (再发行)等操作的话，脚本运行到要求输入证书的时候就可以退出。如果需要进行 notarize，请确保用于 NitroPatcherCli 的 codesign 证书，和之后在 Xcode 用于 codesign NitroPatcherGUIforMac 的证书是同一个。

- 用 Xcode 打开 NitroPatcherGUIforMac.xcodeproj 运行 Build 即可。