{ mkDerivation, base, bytestring, containers, http-types, lib
, prometheus, text, wai
}:
mkDerivation {
  pname = "prometheus-wai";
  version = "0.2.0.0";
  src = ./.;
  libraryHaskellDepends = [
    base bytestring containers http-types prometheus text wai
  ];
  homepage = "https://github.com/NorfairKing/prometheus-wai#readme";
  license = lib.licenses.mit;
}
