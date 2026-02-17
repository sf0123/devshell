{
  description = "flake for haskell hacking";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = inputs@{ self, nixpkgs, ... }: let 
      pkgs = inputs.nixpkgs.legacyPackages.aarch64-darwin;
      hs = pkgs.ghc.withPackages(p: [p.random]);
      full_inputs = with pkgs; [tmux hs ghcid haskell-language-server];
      minimal_inputs = with pkgs; [ tmux hs ghcid ];
      full_shell = mkHsShell full_inputs;
      minimal_shell = mkHsShell minimal_inputs;
      mkHsShell = inp: pkgs.mkShell {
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
    packages.aarch64-darwin.minimal_shell = minimal_shell;
    packages.aarch64-darwin.full_shell = full_shell;
    packages.aarch64-darwin.default = minimal_shell;
  };
}
