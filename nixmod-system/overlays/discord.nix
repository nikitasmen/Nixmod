# Discord >= 1.0.230 dropped the legacy module updater that read
# <config>/<version>/modules, which is where nixpkgs stages the bundled modules,
# so startup fails with "Cannot find module 'discord_desktop_core'".
# localModulesRoot in build_info.json makes Discord load them from the store.
# ponytail: drop this once nixpkgs sets localModulesRoot itself.
self: super: {
  discord-ptb = super.discord-ptb.override {
    unwrappedDiscord = super.discord-ptb.unwrappedDiscord.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ self.jq ];
      postInstall = (old.postInstall or "") + ''
        bi=$out/opt/DiscordPTB/resources/build_info.json
        jq --arg root "$out/opt/DiscordPTB/modules" '.localModulesRoot = $root' $bi > bi.tmp
        mv bi.tmp $bi
      '';
    });
  };
}
