{ lib
, stdenv
, fetchurl
, makeWrapper
, autoPatchelfHook
, nodejs
, libxcb
}:

stdenv.mkDerivation rec {
  pname = "kimi-code";
  version = "2.8.1";

  src = fetchurl {
    url = "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-${version}.tgz";
    hash = "sha256-fjOrq2dAvQ7uqazAT8BQklvgQGFzaDAX9BMywbWg8Qo=";
  };

  clipboardSrc = fetchurl {
    url = "https://registry.npmjs.org/@mariozechner/clipboard/-/clipboard-0.3.9.tgz";
    hash = "sha256-JZhuvuyv+t89HdX5GZhpBX5LZMN9cGnH8xwjHdhrVjk=";
  };

  clipboardLinuxSrc = fetchurl {
    url = "https://registry.npmjs.org/@mariozechner/clipboard-linux-x64-gnu/-/clipboard-linux-x64-gnu-0.3.9.tgz";
    hash = "sha256-EGtPSpIYmRBWkSk338a3ojEdXd82DJaSp2VVlla+sF4=";
  };

  nativeBuildInputs = [ autoPatchelfHook makeWrapper ];
  buildInputs = [ stdenv.cc.cc.lib libxcb ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/libexec/kimi-code
    tar -xzf $src -C $out/libexec/kimi-code --strip-components=1

    mkdir -p $out/libexec/kimi-code/node_modules/@mariozechner/clipboard
    tar -xzf $clipboardSrc \
      -C $out/libexec/kimi-code/node_modules/@mariozechner/clipboard \
      --strip-components=1

    mkdir -p $out/libexec/kimi-code/node_modules/@mariozechner/clipboard-linux-x64-gnu
    tar -xzf $clipboardLinuxSrc \
      -C $out/libexec/kimi-code/node_modules/@mariozechner/clipboard-linux-x64-gnu \
      --strip-components=1

    makeWrapper ${nodejs}/bin/node $out/bin/kimi \
      --add-flags $out/libexec/kimi-code/dist/main.mjs

    runHook postInstall
  '';

  meta = {
    description = "Kimi Code command-line AI coding agent";
    homepage = "https://github.com/MoonshotAI/kimi-code";
    license = lib.licenses.mit;
    mainProgram = "kimi";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
