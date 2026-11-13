{
    lib,
    stdenvNoCC,
    fetchurl,
    makeWrapper,
    nodejs,
}:
stdenvNoCC.mkDerivation rec {
    pname = "some-sass-language-server";
    version = "2.3.9";

    # Upstream publishes a bundled JavaScript distribution with no runtime npm
    # dependencies. Pin that release rather than downloading packages at startup.
    src = fetchurl {
        url = "https://registry.npmjs.org/${pname}/-/${pname}-${version}.tgz";
        hash = "sha512-9/w+pBSKrcZQKBO56k6DoMDk/1G6Q6214zTXcIM9ObsAZ5ic2qESk3BorCrd+fZNsCTH+KQlQIXCv5nCR606lw==";
    };

    nativeBuildInputs = [ makeWrapper ];
    dontBuild = true;
    installPhase = ''
        runHook preInstall
        mkdir -p "$out/lib/${pname}" "$out/bin"
        cp -r bin dist package.json "$out/lib/${pname}/"
        makeWrapper ${lib.getExe nodejs} "$out/bin/${pname}" \
          --add-flags "$out/lib/${pname}/bin/${pname}"
        runHook postInstall
    '';

    meta = {
        description = "Language server for SCSS and Sass";
        homepage = "https://github.com/wkillerud/some-sass";
        license = lib.licenses.mit;
        platforms = lib.platforms.all;
        mainProgram = pname;
    };
}
