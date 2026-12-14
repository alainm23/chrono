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
     * Picks the year of a date written without one ("jan 12", "12/1"), so it isn't in the past:
     * this year if the date is today or later, otherwise the next year with that date.
     *
     * @param month The month, from 1 to 12.
     * @param day The day of the month, or 0 for a whole month ("january"), which counts as
     *            upcoming during that month.
     * @param today The date to compare with; only its day is used, not the time.
     * @return The year to use.
     *
     * @since 1.0.2
     */
    public int upcoming_year (int month, int day, GLib.DateTime today) {
        int year = today.get_year ();
        int today_month = today.get_month ();

        bool passed = month < today_month ||
                      (day > 0 && month == today_month && day < today.get_day_of_month ());
        if (passed) {
            year++;
        }

        // 29 February only exists in leap years; one comes within the next four years.
        if (day > 0) {
            int last_year = year + 4;
            while (year < last_year && !is_valid_date (year, month, day)) {
                year++;
            }
        }

        return year;
    }

    /**
     * Whether @day exists in @month of @year.
     *
     * @since 1.0.2
     */
    public bool is_valid_date (int year, int month, int day) {
        return year >= 1 && month >= 1 && month <= 12 && day >= 1 &&
               day <= GLib.Date.get_days_in_month ((GLib.DateMonth) month, (GLib.DateYear) year);
    }
}
