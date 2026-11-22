# Fish Tank

Fish Tank is a pixel-art aquarium that opens from the Omarchy bar and stays open until you click its icon again.

![Fish Tank open with the lights on](preview.png)

## Install

On Omarchy 4.5.0 with the Quattro shell, run:

```bash
omarchy plugin add https://github.com/TwitchyZombie/fish-tank.git --enable
```

Click the fish icon in the bar. The plugin uses the Qt Quick and Quickshell components included with Omarchy. It needs no additional packages, privileges, services, or network access at runtime.

## Use

- **Fish** adds residents or selects one to check its growth and remove it. You can keep multiple fish of the same species.
- **Feed** drops a pellet in the tank. Click the water to place a pellet at a specific spot. Swimming fish rest their appetite for 24 hours after two pellets. Crabs and sea stars eat leftovers, and both can clean up waste.
- **Decorate** adds and arranges ornaments, including a working bubbler. Drag items to move them, or use the controls to change their size, rotation, or layer. You can also adjust the sand depth and background.
- **Lighting** switches between Lights on, Lights off, and Blacklight. The two darker modes let the tank rest. Fluorescent fish glow under Blacklight.
- A waste warning appears in the panel and on the bar when the tank needs more cleanup. Sustained toxicity can kill fish. Mature piranhas can hunt sufficiently small goldfish, with a shared 24-hour catch cooldown.

Fish Tank stores its tank layout, residents, growth, lighting, and other saved simulation state in its own bar widget entry through the Omarchy shell settings API. The simulation advances while the panel is open and Omarchy animations are enabled. Appetite and predation cooldowns use wall-clock time.

## Remove

```bash
omarchy plugin remove io.github.twitchyzombie.fish-tank
```

Removing the widget can remove its saved tank layout and residents along with its bar entry.

## License

MIT. The bundled pixel sprites and background artwork are drawn by the plugin. The preview shows the running widget.
