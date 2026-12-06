{ config, pkgs, inputs, ... }:

let
  # packages that need to be newer than the stable channel
  pkgs-unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };

  notational-fzf-vim = pkgs-unstable.vimUtils.buildVimPlugin {
    name = "notational-fzf-vim";
    src = pkgs.fetchFromGitHub {
      owner = "Alok";
      repo = "notational-fzf-vim";
      rev = "75c2c31e7cd77397018c5777804666d648557537";
      hash = "sha256-10IVgfdk8gaz4kHUjExtrnntsiFJry2/KRvuHYccqG4=";
    };
  };
in
{
  home = {
    homeDirectory = "/Users/${config.home.username}";
    packages = with pkgs; [
      actionlint
      aws-vault
      awscli2
      colordiff
      difftastic
      fd
      findutils
      fira-code
      fzf
      gh
      gnugrep
      gnupg
      go
      htop
      iosevka # mono font
      jq
      k9s
      krew
      kubecolor
      kubectl
      kubernetes-helm
      kustomize
      mermaid-cli
      minikube
      nh # nix helper: update + diff + switch
      openssl
      parallel
      inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default # pi coding agent
      python313
      python313Packages.ipython
      qrencode
      ripgrep
      silver-searcher
      sshpass
      tree
      unixtools.watch
      vale
      visidata
      websocat
      yq-go
      yubikey-manager
      zbar
      zsh
      zsh-fzf-tab
      zsh-powerlevel10k
    ];
  };

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "22.11";

  home.file = {
    # live link to the repo file, so pi can save its own settings
    pi-settings = {
      source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/dofi/modules/home-manager/dotfiles/pi/settings.json";
      target = ".pi/agent/settings.json";
    };
    pi-keybindings = {
      source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/dofi/modules/home-manager/dotfiles/pi/keybindings.json";
      target = ".pi/agent/keybindings.json";
    };
    pi-extensions = {
      source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/dofi/modules/home-manager/dotfiles/pi/extensions";
      target = ".pi/agent/extensions";
    };
    karabiner = { source = ./dotfiles/config/karabiner; target = ".config/karabiner"; };
    nvim = { source = ./dotfiles/config/nvim; target = ".config/nvim/"; };
    p10k = { source = ./dotfiles/p10k.zsh; target = ".p10k.zsh"; };
    vale = { source = ./dotfiles/vale.ini; target = ".vale.ini"; };
    gitconfig-default = { source = ./dotfiles/config/git/config; target = ".config/git/config"; };
    k8s-zsh = { source = ./dotfiles/k8s.zsh; target = ".k8s.zsh"; };
    git-zsh = { source = ./dotfiles/git.zsh; target = ".git.zsh"; };
    aws-zsh = { source = ./dotfiles/aws.zsh; target = ".aws.zsh"; };
    ghostty = { source = ./dotfiles/config/ghostty; target = ".config/ghostty"; };
    rex = { source = ./dotfiles/config/rex; target = ".config/rex"; };
    neru = { source = ./dotfiles/config/neru; target = ".config/neru"; };
    zshrc = {
      text = builtins.concatStringsSep "\n" ([
        (builtins.readFile dotfiles/zshrc)
        ''
          # add direnv hook
          eval "$(${pkgs.direnv}/bin/direnv hook zsh)"
        ''
      ]);
      target = ".zshrc";
    };
    browser = { source = ./bin/browse.sh; target = "bin/b"; };
    nix = { source = ./dotfiles/config/nix; target = ".config/nix"; };
    k9s = { source = ./dotfiles/config/k9s/config.yaml; target = "Library/Application Support/k9s/config.yaml"; };
    k9s-skins= { source = ./dotfiles/config/k9s/skins; target = "Library/Application Support/k9s/skins"; recursive = true; };
    work = { source = ./bin/work; target = "bin/work"; };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.tmux = {
    enable = true;
    plugins = with pkgs.tmuxPlugins; [
      vim-tmux-navigator
      resurrect
      continuum
    ];
    sensibleOnTop = false;
    historyLimit = 5000;
    clock24 = true;
    extraConfig = builtins.readFile dotfiles/tmux.conf;
  };

  programs.zsh = {
    enable = false;
  };

  programs.neovim = {
    enable = true;
    # newer neovim than stable
    package = pkgs-unstable.neovim-unwrapped;
    # providers are disabled in init.lua (vim.g.loaded_*_provider = 0)
    withRuby = false;
    withPython3 = false;
    # plugins from unstable too, to match neovim (shared luajit)
    plugins = with pkgs-unstable.vimPlugins; [
      cmp-nvim-lsp
      fidget-nvim
      fugitive-gitlab-vim
      fzf-vim
      gitsigns-nvim
      goyo-vim
      gv-vim
      luasnip
      markdown-preview-nvim
      none-ls-nvim
      notational-fzf-vim # custom version
      nvim-autopairs
      nvim-cmp
      nvim-lspconfig
      nvim-treesitter-context
      oil-nvim
      vim-commentary
      vim-fugitive
      vim-gnupg
      vim-obsession
      vim-pencil
      vim-repeat
      vim-rhubarb
      vim-sleuth
      vim-surround
      vim-tmux-navigator
      (nvim-treesitter.withPlugins (
        plugins: with plugins; [
          bash
          c
          clojure
          diff
          dockerfile
          gitignore
          go
          hcl
          kotlin
          lua
          nix
          python
          terraform
          vimdoc
        ]
      ))
    ];

    # language servers and fixers
    extraPackages = with pkgs; [
      # terraform
      terraform-ls
      # python
      python313Packages.pyflakes
      python313Packages.python-lsp-server
      isort
      black
      # nix
      nixpkgs-fmt
      # lua
      stylua
      # yaml
      yaml-language-server
      # github actions
      actionlint
      # sql
      sqlfluff
      # bash
      shellcheck
      bash-language-server
      shfmt
      # go
      gopls
    ];
  };
}
