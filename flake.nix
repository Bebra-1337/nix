{
  description = "BEBRA-PC NixOS configuration";

  # nixConfig нужен для вычисления flake до установки системы (первый запуск).
  # Те же значения есть в nix.settings в configuration.nix — для постоянной конфигурации системы.
  nixConfig = {
    extra-substituters = [
      "https://hyprland.cachix.org"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland = {
      url = "github:hyprwm/Hyprland";
    };

    bebrasoundcloud = {
      url = "github:Bebra-1337/soundcloud-rpc";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    millennium = {
      url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Внутриигровой оверлей Discord (Vulkan-слой + Vencord-плагин).
    # После коммита в ~/discord-overlay: nix flake update discord-overlay
    # Отключено: programs.discord-overlay.enable тоже закомментирован
    # (home/bebra/apps/messaging.nix) — включать только вместе.
    # discord-overlay = {
    #   url = "git+file:///home/bebra/discord-overlay?ref=main";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # Soundboard: звуки в микрофон в обход EasyEffects (PipeWire).
    # После коммита в ~/Projects/soundpad: nix flake update soundpad
    # ОТКЛЮЧЕНО при переезде 2026-12-02: инпут ссылался на локальный путь
    # (~/Projects/soundpad), которого не будет на новой системе.
    # Бэкап репозитория: /mnt/storage/_migration/soundpad/.
    # Пакет в home/bebra/apps/misc.nix тоже закомментирован — включать вместе.
    # soundpad = {
    #   url = "git+file:///home/bebra/Projects/soundpad?ref=main";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      username = "bebra";
      flakeDir = "/home/bebra/nix";

      bebrasoundcloudOverlay = inputs.bebrasoundcloud.overlays.default; # даёт pkgs.soundcloud-rpc
      # soundpadOverlay = inputs.soundpad.overlays.default; # даёт pkgs.soundpad (отключено)
      antigravity-cliOverlay = import ./overlays/antigravity-cli.nix;
      millenniumOverlay = inputs.millennium.overlays.default;
      davinciResolveOverlay = import ./overlays/davinci-resolve.nix;
      idaProOverlay = import ./overlays/ida-pro.nix;

      mkSystem =
        nixosModule: homeModule:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs username flakeDir; };
          modules = [
            {
              nixpkgs.overlays = [
                bebrasoundcloudOverlay
                # soundpadOverlay # отключено: локальный инпут
                antigravity-cliOverlay
                millenniumOverlay
                davinciResolveOverlay
                idaProOverlay
              ];
            }
            ./hosts/BEBRA-PC/configuration.nix
            nixosModule
            inputs.nix-flatpak.nixosModules.nix-flatpak
            inputs.sops-nix.nixosModules.sops
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit inputs username flakeDir; };
                sharedModules = [
                  # Hyprland flake больше не предоставляет Home Manager модуль —
                  # используется wayland.windowManager.hyprland из самого Home Manager,
                  # а пакеты приходят из NixOS-модуля programs.hyprland (package/portalPackage = null).
                  inputs.noctalia.homeModules.default
                  # discord-overlay выключен: см. закомментированный input выше
                  # inputs.discord-overlay.homeManagerModules.default
                ];
                users.bebra = homeModule;
              };
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        # ── Stage 1: VPN + minimal desktop ──
        # sudo nixos-rebuild switch --flake .#BEBRA-PC-bootstrap
        BEBRA-PC-bootstrap = mkSystem ({ ... }: { }) (import ./home/bebra/bootstrap.nix);

        # ── Stage 2: Full config (run after VPN is up) ──
        # sudo nixos-rebuild switch --flake .#BEBRA-PC
        BEBRA-PC =
          mkSystem ({ ... }: { })
            (import ./home/bebra/default.nix);
      };
    };
}
