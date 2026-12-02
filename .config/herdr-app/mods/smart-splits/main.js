// Like smart-splits.nvim with WezTerm. ctrl-h/j/k/l in keys.json run
// "smart-splits.<direction>". In Neovim the key goes to Neovim, which moves
// between its splits and calls `herdr-app do pane.go` at an edge.
// Elsewhere it moves between herdr panes. Needs a shown copy to listen,
// so the layout holds a zero-size block for it.
//
// Keys reach Neovim over its RPC socket (opened in init.lua per terminal).
// `hc keys` is only a fallback: it waits for ~3 s of quiet after the
// person's last key, so a switch right after typing lags.

import { View, div } from "gpui-kit";
import { nextCommand, focused, panes, run, hc, exec, home } from "herdr";

const KEYS = { left: "ctrl+h", down: "ctrl+j", up: "ctrl+k", right: "ctrl+l" };
const NVIM_KEYS = { left: "<C-h>", down: "<C-j>", up: "<C-k>", right: "<C-l>" };
const USER = home().split("/").pop();

async function sendToNvim(terminal, dir) {
  const sock = `/tmp/nvim-herdr-${USER}-${terminal}.sock`;
  try {
    const r = await exec("nvim", ["--server", sock, "--remote-send", NVIM_KEYS[dir]], { timeout: 2000 });
    if (r.code === 0 && !r.stderr) return;
  } catch (_) {}
  await hc(["keys", terminal, KEYS[dir]]);
}

export default class SmartSplits extends View {
  init(_props, cx) {
    cx.spawn(async () => {
      for (;;) {
        const dir = await nextCommand();
        if (!KEYS[dir]) continue;
        const f = focused();
        const pane = f?.pane && panes().find((p) => p.pane === f.pane);
        if (pane?.terminal && pane.program?.key === "nvim") {
          await sendToNvim(pane.terminal, dir);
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
