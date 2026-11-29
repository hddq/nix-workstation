{
  pkgs,
  lib,
  inputs,
  ...
}: {
  options.modules.system.keyd.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Enable keyd service for keyboard remapping.";
  };

  config = {
    # --- Nix Settings ---
    nix = {
      channel.enable = false;
      settings = {
        experimental-features = ["nix-command" "flakes"];
        auto-optimise-store = true;
        min-free = 5 * 1024 * 1024 * 1024; # 5 GiB: trigger auto-GC when free space drops below 5 GiB
        max-free = 15 * 1024 * 1024 * 1024; # Free up to 15 GiB when auto-GC triggers
      };
      optimise.automatic = true;
      registry = {
        n.flake = inputs.nixpkgs;
        nu.flake = inputs.nixpkgs-unstable;
      };
    };
    nixpkgs.config.allowUnfree = true;

    programs = {
      nh = {
        enable = true;
        clean = {
          enable = true;
          dates = "03:00";
          extraArgs = "--keep-since 2d --keep 2";
        };
        flake = "/home/hddq/nixos-config";
      };

      fish.enable = true;
      vim = {
        enable = true;
        defaultEditor = true;
      };
    };

    # --- Locale & Time ---
    time.timeZone = "Europe/Warsaw";
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "pl_PL.UTF-8";
      LC_IDENTIFICATION = "pl_PL.UTF-8";
      LC_MEASUREMENT = "pl_PL.UTF-8";
      LC_MONETARY = "pl_PL.UTF-8";
      LC_NAME = "pl_PL.UTF-8";
      LC_NUMERIC = "pl_PL.UTF-8";
      LC_PAPER = "pl_PL.UTF-8";
      LC_TELEPHONE = "pl_PL.UTF-8";
      LC_TIME = "pl_PL.UTF-8";
    };

    environment.sessionVariables = {
      TIME_STYLE = "long-iso";
      GOFLAGS = "-modcacherw";
    };

    location = {
      provider = "manual";
      # Warsaw
      latitude = 52.2297;
      longitude = 21.0122;
    };

    # --- Console & Keyboard ---
    # console.useXkbConfig = true;
    services = {
      # xserver.xkb = {
      #   layout = "us";
      #   variant = "colemak_dh";
      # };

      # keyd = lib.mkIf config.modules.system.keyd.enable {
      #   enable = true;
      #   keyboards.default = {
      #     ids = ["*"];
      #     settings = {
      #       global = {
      #         overload_tap_timeout = "200";
      #       };
      #       main = {
      #         capslock = "backspace";
      #         leftalt = "overload(nav, leftalt)";
      #         backspace = "capslock";
      #
      #         rightshift = "layer(rightshift_blocked)";
      #       };
      #
      #       "rightshift_blocked:S" = {
      #         "," = "macro()";
      #         "." = "macro()";
      #         "p" = "macro()";
      #         "/" = "macro()";
      #         ";" = "macro()";
      #         "[" = "macro()";
      #         "]" = "macro()";
      #         "'" = "macro()";
      #         "-" = "macro()";
      #         "=" = "macro()";
      #         "\\" = "macro()";
      #         "enter" = "macro()";
      #       };
      #
      #       "nav:A" = {
      #         h = "left";
      #         j = "down";
      #         k = "up";
      #         l = "right";
      #         u = "home";
      #         o = "end";
      #         capslock = "C-backspace";
      #
      #         f1 = "A-f1";
      #         f2 = "A-f2";
      #         f3 = "A-f3";
      #         f4 = "A-f4";
      #         f5 = "A-f5";
      #         f6 = "A-f6";
      #         f7 = "A-f7";
      #         f8 = "A-f8";
      #         f9 = "A-f9";
      #         f10 = "A-f10";
      #         f11 = "A-f11";
      #         f12 = "A-f12";
      #       };
      #     };
      #   };
      # };

      journald.settings.Journal = {
        SystemMaxUse = "128M";
        MaxRetentionSec = "7d";
      };

      openssh.enable = true;
      trezord.enable = true;
    };

    # --- System Packages (Root) ---
    environment.systemPackages = with pkgs; [
      git
      wget
      curl
      jq
    ];

    # --- Fonts ---
    fonts.packages = with pkgs; [
      # Pin 0xProto to 3.4.0+2.300; 3.5.0+2.502 increased vertical metrics by +30% (1.20em -> 1.56em)
      (nerd-fonts._0xproto.overrideAttrs (_old: {
        version = "3.4.0+2.300";
        src = fetchurl {
          url = "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/0xProto.tar.xz";
          hash = "sha256-7/qkwlfB8l5tLVBnnpuEXqs2s0beqe4m9EBdoaIeZCg=";
        };
      }))
    ];

    hardware.ledger.enable = true;
    hardware.keyboard.qmk.enable = true;

    services.udev.extraRules = ''
      # Foostan Corne v3 (Vial)
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="4653", ATTRS{idProduct}=="0001", MODE="0660", GROUP="users", TAG+="uaccess", TAG+="udev-acl"

      # Generic Vial-compatible keyboards
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{serial}=="*vial:f64c2b3c*", MODE="0660", GROUP="users", TAG+="uaccess", TAG+="udev-acl"
    '';

    boot.tmp.cleanOnBoot = true;

    systemd.user.tmpfiles.rules = [
      "e %h/Downloads/ - - - 7d"
    ];
  };
}
