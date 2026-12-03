// cmd-w in keys.json runs "close-or-quit.close". Closes the focused pane,
// or quits Herdr when no spaces are open. Asks first when the pane runs a
// program other than its shell. Needs a shown copy to listen, so the
// layout holds a zero-size block for it.

import { View, div } from "gpui-kit";
import { nextCommand, spaces, panes, run, openOverlay } from "herdr";

export default class CloseOrQuit extends View {
  init(_props, cx) {
    cx.spawn(async () => {
      for (;;) {
        const cmd = await nextCommand();
        if (cmd !== "close") continue;
        if (spaces().length === 0) {
          run("app.quit");
          continue;
        }
        const all = panes();
        const p = all.find((x) => x.focused);
        if (!p) {
          run("pane.close");
          continue;
        }
        // The last pane of the last tab closes its space: skip Herdr's own prompt.
        const space = spaces().find((s) => s.tabs.some((t) => t.id === p.tab));
        const lastPane = all.filter((x) => x.tab === p.tab).length === 1;
        const command =
          space && lastPane && space.tabs.length === 1
            ? { name: "space.close", args: { id: space.id, confirmed: true } }
            : { name: "pane.close", args: { pane: p.pane } };
        if (p.terminal && !p.program.shell) {
          openOverlay({
            mod: "confirm",
            kind: "dialog",
            width: 380,
            height: 160,
            props: {
              title: "Close pane?",
              detail: `${p.program.name} is still running.`,
              command,
            },
          });
        } else {
          run(command.name, command.args);
        }
      }
    });
  }

  render() {
    return div().size_full();
  }
}
