#!/bin/bash
filepath=$(cd "$(dirname "$0")"; pwd)
cd "$filepath"

git clone https://github.com/Xzonn/NitroPatcher --recursive
cd NitroPatcher/NitroPatcherCli

dotnet publish -c Release -f net6.0 -r osx-arm64 \
  -p:PublishReadyToRun=false \
  -p:PublishSingleFile=true \
  -p:SelfContained=true \
  -p:IncludeNativeLibrariesForSelfExtract=true \
  -p:IncludeSymbolsInSingleFile=false \
  -p:EnableCompressionInSingleFile=false \
  -p:DebugType=embedded \
  -p:UseAppHost=true

dotnet publish -c Release -f net6.0 -r osx-x64 \
  -p:PublishReadyToRun=false \
  -p:PublishSingleFile=true \
  -p:SelfContained=true \
  -p:IncludeNativeLibrariesForSelfExtract=true \
  -p:IncludeSymbolsInSingleFile=false \
  -p:EnableCompressionInSingleFile=false \
  -p:DebugType=embedded \
  -p:UseAppHost=true

cd ../..


lipo NitroPatcher/NitroPatcherCli/bin/Release/net6.0/osx-arm64/publish/NitroPatcherCli NitroPatcher/NitroPatcherCli/bin/Release/net6.0/osx-x64/publish/NitroPatcherCli -create -output NitroPatcherGUIforMac/NitroPatcherCli

ENT="NitroPatcherGUIforMac/NitroPatcherCli.entitlements"
CLI="NitroPatcherGUIforMac/NitroPatcherCli"

echo
echo 显示当前电脑可用证书
security find-identity -p codesigning -v

echo "请输入用来签名的证书，例如 Developer ID Application: FirstName LastName (XXXXXXXXX)"
read IDENTITY

# 确保可执行位在签名前设置
chmod +x "$CLI" || true

# 用带 entitlements 的签名覆盖（Hardened Runtime 建议加 --options runtime）
codesign --force --timestamp --options runtime --entitlements "$ENT" -s "$IDENTITY" "$CLI"

echo 检查签名
codesign -d --entitlements - "$CLI"
codesign -dvvv "$CLI"