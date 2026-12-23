// Qt 5.15.2 uses this import for mouse and wheel timestamps. Epoch milliseconds
// overflow wasm32 unsigned long, making separate clicks look like a double click.
mergeInto(LibraryManager.library, {
  emscripten_date_now: function() {
    return performance.now() >>> 0
  }
})
