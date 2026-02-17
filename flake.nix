{
  description = "flake for haskell hacking";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    utils.url = "github:numtide/flake-utils";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    utils,
    ...
  }:
    utils.lib.eachDefaultSystem (
      system: let
        pkgs = inputs.nixpkgs.legacyPackages.${system};
        hs = pkgs.ghc.withPackages (p: [p.random]);
        full_inputs = with pkgs; [tmux hs ghcid haskell-language-server];
        minimal_inputs = with pkgs; [tmux hs ghcid];
        full_shell = mkHsShell full_inputs;
        minimal_shell = mkHsShell minimal_inputs;
        mkHsShell = inp:
          pkgs.mkShell {
            buildInputs = inp;
            shellHook = ''
              temp_dir=''$(mktemp -d)
              cd ''$temp_dir
              pwd
              echo 'main = print "oh, hi, Mark!"' > Main.hs
              tmux new-session -d -s haskell_dev
              tmux split-window -h -t haskell_dev
                     tmux send-keys -t haskell_dev:0.0 'ghcid --command "ghci -w Main.hs" --test "main"' C-m
                     tmux send-keys -t haskell_dev:0.1 'vim Main.hs' C-m
              tmux attach -t haskell_dev
            '';
          };
      in {
        packages = {
          minimal_shell = minimal_shell;
          full_shell = full_shell;
          default = minimal_shell;
        };
        formatter = pkgs.alejandra;
      }
    );
}
