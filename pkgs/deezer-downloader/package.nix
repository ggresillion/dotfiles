{
  lib,
  python3Packages,
  fetchFromGitHub,
  fetchPypi,
}:

let
  # Not in nixpkgs; tiny unmaintained Giphy client.
  giphypop = python3Packages.buildPythonPackage rec {
    pname = "giphypop";
    version = "0.3";
    pyproject = true;
    build-system = [ python3Packages.setuptools ];
    src = fetchPypi {
      inherit pname version;
      sha256 = "8dbdffa520be21dff4f7415913c024bca100458fbb19aea878942cff4ab903f1";
    };
    dependencies = [ python3Packages.requests ];
    doCheck = false;
  };
in
python3Packages.buildPythonApplication rec {
  pname = "deezer-downloader";
  version = "2.15.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kmille";
    repo = "deezer-downloader";
    rev = "v${version}";
    sha256 = "1ixf18fv6nciijghm2dyfbqkf82lzym0961j2kyhli4s8r1g8cc6";
  };

  build-system = [ python3Packages.poetry-core ];
  pythonRelaxDeps = true;

  dependencies =
    with python3Packages;
    [
      requests
      pysocks
      flask
      python-mpd2
      yt-dlp
      pycryptodome
      jinja2
      waitress
      mutagen
      pyotp
    ]
    ++ [ giphypop ];

  doCheck = false; # tests hit the Deezer API
  pythonImportsCheck = [ "deezer_downloader" ];

  meta = {
    description = "Download music from Deezer with a web frontend";
    homepage = "https://github.com/kmille/deezer-downloader";
    license = lib.licenses.mit;
    mainProgram = "deezer-downloader";
  };
}
