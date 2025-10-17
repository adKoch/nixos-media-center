{
  inputs,
  config,
  pkgs,
  ...
}: {
  programs.firefox = {
    enable = true;
    profiles.default = {
      extensions = {
        packages = with inputs.firefox-addons.packages.${pkgs.system}; [
          ublock-origin
          return-youtube-dislikes
          youtube-shorts-block
        ];
      };

      settings = {
        "browser.startup.homepage" = "about:blank";
        "browser.fullscreen.autohide" = true;
        "full-screen-api.enabled" = true;
        "privacy.resistFingerprinting" = false;
        "extensions.autoDisableScopes" = 0;
        "extensions.enabledScopes" = 15;
        "media.hardwaremediakeys.enabled" = true;
        "media.hardware-video-decoding.enabled" = true;
        "layers.acceleration.force-enabled" = true;
      };
    };
  };

  home.packages = with pkgs; [
    # Minimal utilities for media center
  ];

  # Home Manager version
  home.stateVersion = "25.05";
}