# sysload-plasmoid

Compact panel line for KDE Plasma 6: `CPU 45% • RAM 28/47G 59% • Swap 8.2/24G 34% • Disk 328/400G 82%`.
Data comes from ksystemstats (no external commands). Orange/red above thresholds
(CPU 70/90, RAM 80/92, Swap 50/80, Disk 85/93 %). Tooltip/click shows details.

Install / update:  `kpackagetool6 -t Plasma/Applet -i package` (or `-u package`), then
`systemctl --user restart plasma-plasmashell.service`.

Config (in plasma-org.kde.plasma.desktop-appletsrc, applet `[Configuration][General]`):
`diskSensor` = `disk/<filesystem UUID>` (default `disk/all`), `diskLabel`, `intervalMs` (2000).

## License

MIT, see [LICENSE](LICENSE).
