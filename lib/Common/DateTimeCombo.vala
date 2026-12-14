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
     * Joins a date with a time written right after it ("jan 12 10:20", "tomorrow at 3pm",
     * "jan 12, 10:20") or right before it ("10:20 jan 12"). Used by each language's
     * date + time parser, which passes the word that can go between them ("at", "a las").
     */
    internal class DateTimeCombo : Object {
        private TimeParser time_parser;
        private Regex after_date_regex;
        private Regex before_date_regex;

        /**
         * @param connector A regex for the word that can go between a date and the time after
         *                  it, such as ``at`` or ``a\s+las?``.
         */
        public DateTimeCombo (string connector) {
            time_parser = new TimeParser ();

            try {
                // What can follow a date before its time: spaces or a comma, then the connector.
                after_date_regex = new Regex (
                    "^(?:\\s*,\\s*|\\s+)(?:(?:%s)\\s+)?".printf (connector),
                    RegexCompileFlags.CASELESS
                );

                // What can follow a time before its date.
                before_date_regex = new Regex ("^(?:\\s*,\\s*|\\s+)$");
            } catch (Error e) {
                warning ("Error creating date time combo regex: %s", e.message);
            }
        }

        /**
         * Returns @date with the time written next to it in @text, or null if there's none.
         * The matched text covers both, so the caller can remove them from @text.
         */
        public ParseResult? combine (string text, ParseResult? date) {
            if (date == null || date.date == null || date.start_index < 0) {
                return null;
            }

            var result = combine_time_after (text, date);
            if (result == null) {
                result = combine_time_before (text, date);
            }

            return result;
        }

        private ParseResult? combine_time_after (string text, ParseResult date) {
            string after = text.substring (date.end_index);

            MatchInfo match;
            if (!after_date_regex.match (after, 0, out match)) {
                return null;
            }

            int separator_start, separator_end;
            match.fetch_pos (0, out separator_start, out separator_end);

            var time = time_parser.parse (after.substring (separator_end));
            if (time == null || time.date == null || time.start_index != 0) {
                return null;
            }

            return join (text, date, time.date, date.start_index, date.end_index + separator_end + time.end_index);
        }

        private ParseResult? combine_time_before (string text, ParseResult date) {
            string before = text.substring (0, date.start_index);

            // The last time in the text before the date.
            ParseResult? last_time = null;
            int last_offset = 0;
            int offset = 0;
            while (offset < before.length) {
                var time = time_parser.parse (before.substring (offset));
                if (time == null || time.date == null) {
                    break;
                }

                last_time = time;
                last_offset = offset;
                offset += time.end_index;
            }

            if (last_time == null) {
                return null;
            }

            // Only spaces or a comma can be left between the time and the date.
            if (!before_date_regex.match (before.substring (last_offset + last_time.end_index))) {
                return null;
            }

            return join (text, date, last_time.date, last_offset + last_time.start_index, date.end_index);
        }

        private ParseResult join (string text, ParseResult date, DateTime time, int start, int end) {
            var result = new ParseResult ();
            result.date = new DateTime.local (
                date.date.get_year (),
                date.date.get_month (),
                date.date.get_day_of_month (),
                time.get_hour (),
                time.get_minute (),
                0
            );
            result.start_index = start;
            result.end_index = end;
            result.matched_text = text.substring (start, end - start);

            return result;
        }
    }
}
