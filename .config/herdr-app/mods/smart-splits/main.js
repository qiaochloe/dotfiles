// Like smart-splits.nvim with WezTerm. ctrl-h/j/k/l in keys.json run
// "smart-splits.<direction>". In Neovim the key goes to Neovim, which moves
// between its splits and calls `herdr-app do pane.go` at an edge.
// Elsewhere it moves between herdr panes. Needs a shown copy to listen,
// so the layout holds a zero-size block for it.

import { View, div } from "gpui-kit";
import { nextCommand, focused, panes, run, hc } from "herdr";

const KEYS = { left: "ctrl+h", down: "ctrl+j", up: "ctrl+k", right: "ctrl+l" };

export default class SmartSplits extends View {
  init(_props, cx) {
    cx.spawn(async () => {
      for (;;) {
        const dir = await nextCommand();
        if (!KEYS[dir]) continue;
        const f = focused();
        const pane = f?.pane && panes().find((p) => p.pane === f.pane);
        if (pane?.terminal && pane.program?.key === "nvim") {
          await hc(["keys", pane.terminal, KEYS[dir]]);
        } else {
          run("pane.go", { direction: dir });
        }
      }
    });
  }

  render() {
    return div().size_full();
  }
}
