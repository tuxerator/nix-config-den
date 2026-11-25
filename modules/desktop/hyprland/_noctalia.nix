{ lib, noctalia }:
let
  inherit (builtins) toJSON;

  entries = noctalia;
  binds = lib.concatMap (entry: entry.binds or [ ]) entries;
  windows = lib.concatMap (entry: entry.windows or [ ]) entries;
  layers = lib.concatMap (entry: entry.layers or [ ]) entries;

  luaKey = bind: lib.concatStringsSep " + " ((bind.mods or [ ]) ++ [ bind.key ]);

  bindOptions =
    bind:
    let
      opts =
        lib.optional (bind.repeat or false) "repeating = true"
        ++ lib.optional (bind.locked or false) "locked = true";
    in
    lib.optionalString (opts != [ ]) ", { ${lib.concatStringsSep ", " opts} }";

  renderBind =
    bind:
    "hl.bind(${toJSON (luaKey bind)}, hl.dsp.exec_cmd(${toJSON "noctalia msg ${bind.command}"})${bindOptions bind})";

  renderWindow =
    window:
    let
      match = window.match or { };
      size = window.size or null;
      appId = if match ? appId then match.appId else (match.class or "");
    in
    ''
      hl.window_rule({
        name = ${toJSON (window.name or "noctalia-window")},
        match = {
          class = ${toJSON appId},
          ${lib.optionalString (match ? title) "title = ${toJSON match.title},"}
        },
        ${lib.optionalString (window.float or false) "float = true,"}
        ${lib.optionalString (size != null) "size = { ${toString size.width}, ${toString size.height} },"}
      })
    '';

  renderLayer =
    layer:
    let
      match = layer.match or { };
    in
    ''
      hl.layer_rule({
        name = ${toJSON (layer.name or "noctalia-layer")},
        match = { namespace = ${toJSON (match.namespace or "")} },
        ${lib.optionalString (!(layer.animations or true)) "no_anim = true,"}
        ${lib.optionalString (layer ? blur) "blur = ${lib.boolToString layer.blur},"}
        ${lib.optionalString (layer ? blurPopups) "blur_popups = ${lib.boolToString layer.blurPopups},"}
        ${lib.optionalString (layer ? ignoreAlpha) "ignore_alpha = ${toString layer.ignoreAlpha},"}
      })
    '';

  renderRules =
    lib.concatMapStringsSep "\n" renderWindow windows
    + lib.concatMapStringsSep "\n" renderLayer layers;
in
lib.optionalAttrs (binds != [ ]) {
  "input.zz-noctalia".content = lib.concatMapStringsSep "\n" renderBind binds;
}
// lib.optionalAttrs (windows != [ ] || layers != [ ]) {
  "rules.zz-noctalia".content = renderRules;
}
