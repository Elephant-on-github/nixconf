{ pkgs, lib, inputs, ... }:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "eagle";
  home.homeDirectory = "/home/eagle";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    pkgs.hello
	pkgs.fastfetch
	pkgs.bat
	pkgs.nixfmt-tree
	pkgs.swaybg
	pkgs.ripgrep
	pkgs.fzf
	pkgs.fd
	pkgs.git
	pkgs.gh
	pkgs.ulauncher

		
	pkgs.gnomeExtensions.vitals
	
    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];
  
  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };
  # Colors, fonts, font size and opacity come from Stylix.
  programs.wezterm = {
    enable = true;
    settings = {
      default_prog = [ "zsh" ];
      enable_scroll_bar = true;
      window_frame = {
        font = lib.generators.mkLuaInline ''wezterm.font { family = "Roboto", weight = "Bold" }'';
        font_size = 12.0;
      };
    };
  };

  # Built from source with Bun via the official OpenCode flake (rolling dev).
  programs.opencode = {
    enable = true;
    package = inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.opencode;
  };
  
  programs.zoxide.enable = true;
  programs.zsh =  {
    enable = true;
	enableCompletion = true;
	autosuggestion.enable = true;
	syntaxHighlighting.enable = true;
 	shellAliases = {
	   ll = "ls -l";
	   update = "sudo nixos-rebuild switch";
	   cat = "bat";
	   nixcom  = "git add . && git commit . -m $1";
	};
	history.size = 10000;
	oh-my-zsh = {
		enable = true;
		plugins = ["git"];
		theme = "eastwood";
	};
  };

  
  home.shell.enableShellIntegration = true;

  #Gnome Extensions
  dconf = {
    enable = true;
    settings = {
    	"org/gnome/shell" = {
    	  disable-user-extensions = false;
    	  disabled-extensions = [ ];
    	  enabled-extensions = [
			"Vitals@CoreCoding.com"
    	  ];
    	};
    	"org/gnome/shell/extensions/vitals" = {
    		  hot-sensors = ["_processor_usage_" "_memory_usage_"];
    		  position-in-panel = 2;
    		  use-higher-precision = false;
    		  alphabetize = true;
    		  hide-zeros = false;
    		  show-voltage = false;
    		  show-network = false;
    		  show-storage = false;
    		  show-battery = false;
    		  menu-centered = true;
    		  icon-style = 1;
    		  
    		  
    	};
    	"org/gnome/settings-daemon/plugins/media-keys" = {
    	  next = [ "<Shift><Control>n" ];
    	  previous = [ "<Shift><Control>p" ];
    	  play = [ "<Shift><Control>space" ];
    	  custom-keybindings = [
    	    "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
    	    "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
    	   ];
    	};
    	"org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
    		  name = "Wezterm";
    		  command = "wezterm";
    		  binding = "<Super>Return";
    	};
    	"org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
    	    		  name = "launcher";
    	    		  command = "ulauncher";
    	    		  binding = "<Super>space";
    	};
    };
  };
  
  home.sessionVariables = {
    EDITOR = "micro";
	GSK_RENDERER = "ngl";
	OPENCODE_DISABLE_AUTOUPDATE = "true";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
