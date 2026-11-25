{
  den.aspects.base = {
    nixos = {
      i18n = {
        defaultLocale = "en_DK.UTF-8";
      };

      services.automatic-timezoned.enable = true;
    };
  };
}
