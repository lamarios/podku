{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    // Opt Safari (webkit) and Firefox (gecko) into the WebAssembly build.
    // Chromium (blink) already uses it by default. Browsers that can't run
    // WASM fall back to the JS build automatically.
    wasmAllowList: {
      blink: true,
      webkit: true,
      gecko: true,
    },
  },
});
