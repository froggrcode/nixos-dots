/* See LICENSE file for copyright and license details. */

/* interval between updates (in ms) */
const unsigned int interval = 1000;

/* text to show if no value can be retrieved */
static const char unknown_str[] = "n/a";

/* maximum output string length */
#define MAXLEN 2048

/*
 * dwm (status2d) reads the ^...^ codes in the formats below:
 *   ^c#rrggbb^ text color    ^b#rrggbb^ background (text only)
 *   ^d^        back to the bar's normal colors
 * Your bar is teal (#5FA5A8) with dark text, so each item is a dark "pill"
 * (^b#101010^) with its own Vesper-Berserk text color.
 * A literal % in a format must be written %%.
 *
 *   now playing  #8FE4E8  light blue      volume   #7AC2C5  bright teal
 *   battery      #9E8462  parchment       date     #FF3B30  crimson
 *
 * Check the battery name with: ls /sys/class/power_supply
 */
// static const struct arg args[] = {
// 	/* function       format                                  argument */
//
// 	/* now playing: prints nothing at all (no empty pill) when MPD is stopped */
// 	{ run_command,    "%s",
// 	  "t=$(mpc current | cut -c1-40); [ -n \"$t\" ] && printf '^b#101010^^c#8FE4E8^ %s ^d^ ' \"$t\"" },
//
// 	{ run_command,    "^b#101010^^c#7aa2f7^  %s ^d^ ",     "pamixer --get-volume-human" },
//
// 	/* battery: percent and charge state share one pill */
// 	{ battery_perc,   "^b#101010^^c#9ece6a^ 󱊣 %s%%",        "BAT0" },
// 	{ battery_state,  "%s ^d^ ",                              "BAT0" },
//
// 	{ datetime,       "^b#101010^^c#bb9af7^ 󰸗 %s ^d^",          "%a %d %b  %H:%M" },
// };
static const struct arg args[] = {
	/* function format          argument */

	/* now playing: prints nothing at all (no empty pill) when MPD is stopped */
	{ run_command, "%s",
	  "t=$(mpc current | cut -c1-40); [ -n \"$t\" ] && printf '^b#13141f^^c#7ec4e6^  %s ^d^ ' \"$t\"" },

	/* volume */
	{ run_command, "^b#13141f^^c#5c94eb^  %s ^d^ ", "pamixer --get-volume-human" },

	/* battery: percent and charge state share one pill */
	{ battery_perc, "^b#13141f^^c#39d98a^  %s%%", "BAT0" },
	{ battery_state, "%s ^d^ ",                    "BAT0" },

	/* datetime */
	{ datetime,     "^b#13141f^^c#e04f44^  %s ^d^", "%a %d %b  %H:%M" },
};

