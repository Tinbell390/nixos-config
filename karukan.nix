{ lib
, stdenv
, fetchFromGitHub
, fetchurl
, cmake
, pkg-config
, gnumake
, rustc
, cargo
, rustPlatform
, llvmPackages
, openssl
, oniguruma
, libxkbcommon
, kdePackages
, fcitx5
, gnutar
}:

let
  src = fetchFromGitHub {
    owner = "togatoga";
    repo = "karukan";
    rev = "9e98d966d2481d2aefe9910416ce78778462fca6";
    hash = "sha256-fZHr2hObJ2me73jcXFvBYaJLE4Kbu7wmahFBJMvs2Fg=";
  };

  dictArchive = fetchurl {
    url = "https://github.com/togatoga/karukan/releases/download/v0.1.0/dict.tgz";
    hash = "sha256-8ZTSUmv4JmIrxbr3wH51Ja2b3i3GOJbNkpBFKDpK7M0=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit src;
    hash = "sha256-Wz/RO6wm9mjcyjPaUrFFXFj2DVqa1+D0qU04ih1xAMo=";
  };

in
stdenv.mkDerivation {
  pname = "fcitx5-karukan";
  version = "0.1.0";

  inherit src cargoDeps;

  nativeBuildInputs = [
    cmake
    pkg-config
    gnumake
    rustc
    cargo
    rustPlatform.cargoSetupHook
    llvmPackages.clang
    llvmPackages.libclang
    kdePackages.extra-cmake-modules
    gnutar
  ];

buildInputs = [
  fcitx5
  libxkbcommon
  openssl
  oniguruma
];

  LIBCLANG_PATH = "${llvmPackages.libclang.lib}/lib";
  KARUKAN_NATIVE = "OFF";

  # cargoSetupHookによるシステムAWS-LCの強制を解除
  AWS_LC_SYS_USE_SYSTEM = "0";

  postPatch = ''
    substituteInPlace karukan-im/core/config/default.toml \
      --replace-fail '[conversion]' \
      '[conversion]
dict_path = "${placeholder "out"}/share/karukan-im/dict.bin"'
  '';

  configurePhase = ''
    runHook preConfigure
    cmake \
      -S karukan-im/fcitx5/fcitx5-addon \
      -B build \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX="$out" \
      -DCMAKE_INSTALL_LIBDIR=lib \
      -DKARUKAN_NATIVE=OFF
    runHook postConfigure
  '';

  buildPhase = ''
  runHook preBuild

  # cargoSetupHookによる設定を上書き
  export AWS_LC_SYS_USE_SYSTEM=0

  cmake --build build --parallel "$NIX_BUILD_CORES"
  runHook postBuild
'';

  installPhase = ''
    runHook preInstall
    cmake --install build
    mkdir -p "$out/share/karukan-im"
    tar -xzf "${dictArchive}" -C "$out/share/karukan-im"
    runHook postInstall
  '';

  meta = {
    description = "Japanese input method for Fcitx5";
    homepage = "https://github.com/togatoga/karukan";
    license = with lib.licenses; [ mit asl20 ];
    platforms = lib.platforms.linux;
  };
}
