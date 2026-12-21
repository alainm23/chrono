/*
 * Copyright © 2026 Alain M. (https://github.com/alainm23/planify)
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public
 * License as published by the Free Software Foundation; either
 * version 3 of the License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * General Public License for more details.
 *
 * You should have received a copy of the GNU General Public
 * License along with this program; if not, write to the
 * Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301 USA
 *
 * Authored by: Alain M. <alainmh23@gmail.com>
 */

namespace Chrono {
    /**
     * Spanish weekday parser
     *
     * Supports: lunes, el viernes, este viernes, el próximo lunes, próximo lunes,
     * el lunes que viene
     *
     * A plain or "próximo" weekday is the next one after today ("lunes" on a Monday is a
     * week away); "este" is today when it's that day. Accents are optional.
     */
    public class ESWeekdayParser : Object {
        private Regex weekday_regex;

        public ESWeekdayParser () {
            try {
                weekday_regex = new Regex (
                    "\\b(?:(el\\s+pr[oó]ximo|pr[oó]ximo|este|el)\\s+)?" +
                    "(lunes|martes|mi[eé]rcoles|jueves|viernes|s[aá]bado|domingo)" +
                    "(?:\\s+que\\s+viene)?\\b",
                    RegexCompileFlags.CASELESS
                );
            } catch (Error e) {
                warning ("Error creating weekday regex: %s", e.message);
            }
        }

        public ParseResult? parse (string text) {
            MatchInfo match;
            if (!weekday_regex.match (text, 0, out match)) {
                return null;
            }

            string modifier = (match.fetch (1) ?? "").down ();
            int weekday = get_weekday (match.fetch (2).down ());
            if (weekday < 1) {
                return null;
            }

            var result = new ParseResult ();
            result.date = next_weekday (new DateTime.now_local (), weekday, modifier == "este");

            int start_pos, end_pos;
            match.fetch_pos (0, out start_pos, out end_pos);
            result.start_index = start_pos;
            result.end_index = end_pos;
            result.matched_text = match.fetch (0);

            return result;
        }

        // 1 is Monday, as in GLib.DateTime.get_day_of_week ().
        private static int get_weekday (string name) {
            switch (name) {
                case "lunes": return 1;
                case "martes": return 2;
                case "miércoles":
                case "miercoles": return 3;
                case "jueves": return 4;
                case "viernes": return 5;
                case "sábado":
                case "sabado": return 6;
                case "domingo": return 7;
                default: return 0;
            }
        }
    }
}
