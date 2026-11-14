{ lib, pkgs, ... }:
let
    someSassLanguageServer = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
        pname = "some-sass-language-server";
        version = "2.3.9";

        # Upstream publishes a bundled JavaScript distribution with no runtime npm
        # dependencies. Pin that release rather than downloading packages at startup.
        src = pkgs.fetchurl {
            url = "https://registry.npmjs.org/${finalAttrs.pname}/-/${finalAttrs.pname}-${finalAttrs.version}.tgz";
            hash = "sha512-9/w+pBSKrcZQKBO56k6DoMDk/1G6Q6214zTXcIM9ObsAZ5ic2qESk3BorCrd+fZNsCTH+KQlQIXCv5nCR606lw==";
        };

        nativeBuildInputs = [ pkgs.makeWrapper ];
        dontBuild = true;
        installPhase = ''
            runHook preInstall
            mkdir -p "$out/lib/${finalAttrs.pname}" "$out/bin"
            cp -r bin dist package.json "$out/lib/${finalAttrs.pname}/"
            makeWrapper ${lib.getExe pkgs.nodejs} "$out/bin/${finalAttrs.pname}" \
              --add-flags "$out/lib/${finalAttrs.pname}/bin/${finalAttrs.pname}"
            runHook postInstall
        '';

        meta = {
            description = "Language server for SCSS and Sass";
            homepage = "https://github.com/wkillerud/some-sass";
            license = lib.licenses.mit;
            platforms = lib.platforms.all;
            mainProgram = finalAttrs.pname;
        };
    });
in
{
    programs.nixvim.lsp.servers.somesass_ls = {
        enable = lib.mkDefault true;
        package = lib.mkDefault someSassLanguageServer;
    };
}
