{ stdenv, nodejs, makeWrapper }:

stdenv.mkDerivation {
    pname = "ueb";
    version = "0.0.1";
    
    src = ./.;
    nativeBuildInputs = [ makeWrapper ];
    dontBuild = true;
    
    installPhase = ''
        mkdir -p $out/share/ueb
        cp server.js index.html $out/share/ueb/

        makeWrapper ${nodejs}/bin/node $out/bin/ueb --add-flags $out/share/ueb/server.js
    '';
}
