/*
 * Copyright © 2025 Alain M. (https://github.com/alainm23/planify)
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
    public class SlashParser : Object {
        private Regex slash_regex;

        /**
         * Whether "a/b" is read as day/month. Defaults to the order of the locale's date
         * format (month/day in the US, day/month in most other places). Dates with dots
         * are always day/month.
         */
        public bool day_first { get; set; default = locale_is_day_first (); }

        //  Date format with slash "/" (or dot ".") between numbers.
        //  For examples:
        //   - 7/10
        //  - 7/12/2020
        //  - 7.12.2020
        
        public SlashParser () {
            try {
                // Matches: d/m, d/m/y, d.m, d.m.y
                slash_regex = new Regex (
                    "(\\d{1,2})[/\\.](\\d{1,2})(?:[/\\.](\\d{2,4}))?",
                    RegexCompileFlags.CASELESS
                );
            } catch (Error e) {
                warning ("Error creating slash regex: %s", e.message);
            }
        }
        
        public ParseResult? parse (string text) {
            MatchInfo match;
            if (!slash_regex.match (text, 0, out match)) {
                return null;
            }
            
            int first = int.parse (match.fetch (1));
            int second = int.parse (match.fetch (2));
            bool uses_dot = match.fetch (0).contains (".");
            
            var now = new DateTime.now_local ();
            // Without a year, check the day in a leap year so "29/2" is accepted; the real year
            // is picked below, once the order of day and month is known.
            int year = 2000;
            bool has_year = false;
            
            string? year_str = match.fetch (3);
            if (year_str != null && year_str.length > 0) {
                year = int.parse (year_str);
                has_year = true;
                if (year < 100) {
                    year += 2000;
                }
            }

            bool read_day_first = uses_dot || day_first;
            int day = read_day_first ? first : second;
            int month = read_day_first ? second : first;

            // Only one order is a real date (e.g. "25/12" in the US): use that one.
            if (!is_valid_date (year, month, day) && is_valid_date (year, day, month)) {
                int swap = day;
                day = month;
                month = swap;
            }

            if (!is_valid_date (year, month, day)) {
                return null;
            }

            // Without a year, a date that has passed means the next one.
            if (!has_year) {
                year = upcoming_year (month, day, now);
            }
            
            var result = new ParseResult ();
            result.date = new DateTime.local (year, month, day, 0, 0, 0);
            
            int start_pos, end_pos;
            match.fetch_pos (0, out start_pos, out end_pos);
            result.start_index = start_pos;
            result.end_index = end_pos;
            result.matched_text = match.fetch (0);
            
            return result;
        }

        // Formats a date whose day and month can't be confused (22 November) with the
        // locale's date format (%x) and checks which one comes first.
        private static bool locale_is_day_first () {
            string formatted = new DateTime.local (2000, 11, 22, 0, 0, 0).format ("%x");
            int day_index = formatted.index_of ("22");
            int month_index = formatted.index_of ("11");

            if (day_index < 0 || month_index < 0) {
                return true;
            }

            return day_index < month_index;
        }
    }
}
