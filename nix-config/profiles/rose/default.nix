{
  inputs,
  nixpkgsConfig,
  globals,
}:
with inputs;
  nix-darwin.lib.darwinSystem {
    system = "aarch64-darwin";

    # Make all inputs available in imported files
    specialArgs = {inherit inputs;};

    modules = [
      ../../darwin
      ({
        pkgs,
        inputs,
        ...
      }: {
        nixpkgs.config = nixpkgsConfig;
        nixpkgs.overlays = [
          inputs.herdr.overlays.default
          # worktrunk's test suite probes the process table for its own/child
          # pid, which the Nix build sandbox on macOS hides, so those tests
          # always fail here even though the built binary is fine.
          (final: prev: {
            worktrunk = prev.worktrunk.overrideAttrs (_: {doCheck = false;});
          })
          # tmux 3.7's configure refuses to run on macOS unless jemalloc is
          # explicitly enabled or disabled. nixpkgs master already passes
          # --enable-jemalloc; drop this once that reaches unstable.
          (final: prev: {
            tmux = prev.tmux.overrideAttrs (old: {
              buildInputs = old.buildInputs ++ [final.jemalloc];
              configureFlags = old.configureFlags ++ ["--enable-jemalloc"];
            });
          })
          # Atlassian Teamwork Graph CLI isn't in nixpkgs; it ships prebuilt
          # binaries only. Bump version + hash from
          # https://teamwork-graph.atlassian.com/cli/manifest.json
          (final: prev: {
            twg = prev.stdenvNoCC.mkDerivation rec {
              pname = "twg";
              version = "1.3.8";
              src = prev.fetchurl {
                url = "https://teamwork-graph.atlassian.com/cli/twg-darwin-arm64-v${version}";
                hash = "sha256-EC94ZcmNlOrQ/3mb3VVsodXngkDUpDG9Z+Dzbcy0USQ=";
              };
              dontUnpack = true;
              installPhase = "install -Dm755 $src $out/bin/twg";
            };
          })
        ];

        # Drop both when nix-darwin fixes it upstream.
        documentation.doc.enable = false;
        system.tools.darwin-uninstaller.enable = false;

        environment = {
          systemPackages = [
            # GUI apps
            pkgs.mkalias
            pkgs.appcleaner
          ];
          etc = {
            "containers/containers.conf.d/99-gvproxy-path.conf".text = ''
              [engine]
              helper_binaries_dir = ["${pkgs.gvproxy}/bin"]
            '';
          };
        };

        # The platform the configuration will be used on.
        nixpkgs.hostPlatform = "aarch64-darwin";

        system = {
          stateVersion = 5;
          configurationRevision = self.rev or self.dirtyRev or null;
        };

        # Set the home directory
        users.users.${globals.user} = {
          home = "/Users/${globals.user}";
          shell = pkgs.zsh;
        };

        networking = {
          computerName = globals.macHostname;
          hostName = globals.macHostname;
          localHostName = globals.macHostname;
        };

        nix = {
          # Enable flakes
          gc = {automatic = false;};

          settings = {
            allowed-users = [globals.user];
            experimental-features = "flakes nix-command";
            warn-dirty = false;
            download-buffer-size = 134217728; # 128 MB
          };
        };
      })
      home-manager.darwinModules.home-manager
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
          extraSpecialArgs = {
            inherit inputs;
            pkgs-zsh-fzf-tab =
              import inputs.nixpkgs-zsh-fzf-tab {system = "aarch64-darwin";};
          };
          users.${globals.user} = {
            pkgs,
            config,
            ...
          }:
            with inputs; {
              imports = [
                ../../home-manager
                ../../shell
                inputs.zen-browser.homeModules.default
              ];
              home.username = globals.user;
              home.stateVersion = "25.05";

              # For this profile, provide the python, frontend, and devops packages
              # without going to devshell.
              home.packages = let
                gdk =
                  pkgs.google-cloud-sdk.withExtraComponents
                  (with pkgs.google-cloud-sdk.components; [gke-gcloud-auth-plugin]);
              in
                with pkgs; [
                  # AI
                  herdr
                  glow
                  delta
                  worktrunk
                  twg

                  # Java
                  # jdk21_headless

                  # Python
                  uv

                  # Javascript
                  # pnpm
                  # supabase-cli
                  # codex

                  # Security
                  # sherlock
                  # exiftool

                  # Golang
                  air
                  gotestsum
                  delve
                  cue
                  golangci-lint
                  redocly
                  go-mockery
                  go-swag
                  buf

                  # Rust
                  alejandra
                  watchexec

                  # Lua
                  luarocks
                  stylua

                  # Nix
                  nixd
                  statix

                  # Infrastructure
                  awscli2
                  openfortivpn
                  # azure-cli
                  ssm-session-manager-plugin
                  trivy
                  helmfile
                  k9s
                  kustomize
                  stern
                  kubectx
                  tflint
                  docker-compose
                  gdk

                  # Mobile Dev
                  # cocoapods

                  # Databases
                  # riot-redis
                  pgroll

                  # Streaming
                  # keycastr # Visualize keystrokes
                  # perl
                ];

              programs.zen-browser.enable = true;

              programs.mise.globalConfig.tools = {
                java = "temurin-25";
                "npm:@luxuryescapes/cli" = "latest";
                bun = "latest";
                python = "latest";
                go = "latest";
                rust = "latest";
                terraform = "latest";
                terragrunt = "latest";
                pulumi = "latest";
                kubectl = "latest";
                helm = "latest";
              };

              home.activation.miseInstall = config.lib.dag.entryAfter ["writeBoundary"] ''
                export PATH="$PATH:/usr/bin"
                run ${config.programs.mise.package}/bin/mise install --yes \
                  || echo "mise install failed; run it manually"
              '';

              home.sessionVariables = {
                GOPATH = "${config.home.homeDirectory}/go";
                GOBIN = "${config.home.homeDirectory}/go/bin";
              };
            };
        };
      }
      nix-homebrew.darwinModules.nix-homebrew
      {
        nix-homebrew = {
          # Install Homebew under the default prefix
          enable = true;

          # Apple Sillicon config
          enableRosetta = true;
          user = globals.user;

          # Automatically migrate existing Homebew installations
          autoMigrate = true;
        };
      }
    ];
  }
