void test_iso_parser () {
    var chrono = new Chrono.Core ();
    
    // Test YYYY-MM-DD
    print ("Testing: '2024-03-15'\n");
    var result = chrono.parse ("2024-03-15");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_year () == 2024);
    assert (result.date.get_month () == 3);
    assert (result.date.get_day_of_month () == 15);
    
    // Test YYYY-MM-DDThh:mm
    print ("Testing: '2024-12-25T14:30'\n");
    result = chrono.parse ("2024-12-25T14:30");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_year () == 2024);
    assert (result.date.get_month () == 12);
    assert (result.date.get_day_of_month () == 25);
    assert (result.date.get_hour () == 14);
    assert (result.date.get_minute () == 30);
}

void test_slash_parser () {
    var chrono = new Chrono.Core ();
    
    // Test d/m
    print ("Testing: '15/3'\n");
    var result = chrono.parse ("15/3");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_day_of_month () == 15);
    assert (result.date.get_month () == 3);
    
    // Test d/m/yyyy
    print ("Testing: '25/12/2024'\n");
    result = chrono.parse ("25/12/2024");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_day_of_month () == 25);
    assert (result.date.get_month () == 12);
    assert (result.date.get_year () == 2024);
    
    // Test d.m.yyyy
    print ("Testing: '1.1.2025'\n");
    result = chrono.parse ("1.1.2025");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_day_of_month () == 1);
    assert (result.date.get_month () == 1);
    assert (result.date.get_year () == 2025);
}

void test_slash_parser_order () {
    var parser = new Chrono.SlashParser ();

    parser.day_first = false;
    var result = parser.parse ("10/01");
    assert (result != null);
    assert (result.date.get_month () == 10);
    assert (result.date.get_day_of_month () == 1);

    parser.day_first = true;
    result = parser.parse ("10/01");
    assert (result != null);
    assert (result.date.get_month () == 1);
    assert (result.date.get_day_of_month () == 10);

    // Only valid as day/month, even when month/day is preferred.
    parser.day_first = false;
    result = parser.parse ("25/12");
    assert (result != null);
    assert (result.date.get_month () == 12);
    assert (result.date.get_day_of_month () == 25);

    // Dots are always day/month.
    result = parser.parse ("10.01.2025");
    assert (result != null);
    assert (result.date.get_month () == 1);
    assert (result.date.get_day_of_month () == 10);

    // Not a date in either order.
    assert (parser.parse ("31/31") == null);
}

void test_time_parser () {
    var chrono = new Chrono.Core ();
    
    // Test 24h format
    print ("Testing: '14:30'\n");
    var result = chrono.parse ("14:30");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 14);
    assert (result.date.get_minute () == 30);
    
    // Test 12h format with pm
    print ("Testing: '3pm'\n");
    result = chrono.parse ("3pm");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 15);
    
    // Test 12h format with am
    print ("Testing: '9:30am'\n");
    result = chrono.parse ("9:30am");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 9);
    assert (result.date.get_minute () == 30);
}

void test_casual_date_parser () {
    var chrono = new Chrono.Core ();
    var now = new DateTime.now_local ();
    
    // Test today
    print ("Testing: 'today'\n");
    var result = chrono.parse ("today");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_day_of_month () == now.get_day_of_month ());
    
    // Test tomorrow
    print ("Testing: 'tomorrow'\n");
    result = chrono.parse ("tomorrow");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    var tomorrow = now.add_days (1);
    assert (result.date.get_day_of_month () == tomorrow.get_day_of_month ());
    
    // Test yesterday
    print ("Testing: 'yesterday'\n");
    result = chrono.parse ("yesterday");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    var yesterday = now.add_days (-1);
    assert (result.date.get_day_of_month () == yesterday.get_day_of_month ());
}

void test_casual_time_parser () {
    var chrono = new Chrono.Core ();
    
    // Test morning
    print ("Testing: 'morning'\n");
    var result = chrono.parse ("morning");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 9);
    
    // Test afternoon
    print ("Testing: 'afternoon'\n");
    result = chrono.parse ("afternoon");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 14);
    
    // Test midnight
    print ("Testing: 'midnight'\n");
    result = chrono.parse ("midnight");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 0);
    
    // Test noon
    print ("Testing: 'noon'\n");
    result = chrono.parse ("noon");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 12);
}

void test_month_name_parser () {
    var chrono = new Chrono.Core ();
    
    // Test March 15
    print ("Testing: 'March 15'\n");
    var result = chrono.parse ("March 15");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_month () == 3);
    assert (result.date.get_day_of_month () == 15);
    
    // Test 15 March
    print ("Testing: '15 March'\n");
    result = chrono.parse ("15 March");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_month () == 3);
    assert (result.date.get_day_of_month () == 15);
    
    // Test Dec 25, 2024
    print ("Testing: 'Dec 25, 2024'\n");
    result = chrono.parse ("Dec 25, 2024");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_month () == 12);
    assert (result.date.get_day_of_month () == 25);
    assert (result.date.get_year () == 2024);
    
    // Test January 2012
    print ("Testing: 'January 2012'\n");
    result = chrono.parse ("January 2012");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_month () == 1);
    assert (result.date.get_year () == 2012);
    
    // Test January
    print ("Testing: 'January'\n");
    result = chrono.parse ("January");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_month () == 1);
}

void test_relative_date_parser () {
    var chrono = new Chrono.Core ();
    var now = new DateTime.now_local ();
    
    // Test next week
    print ("Testing: 'next week'\n");
    var result = chrono.parse ("next week");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    
    // Test last month
    print ("Testing: 'last month'\n");
    result = chrono.parse ("last month");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    
    // Test this year
    print ("Testing: 'this year'\n");
    result = chrono.parse ("this year");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
}

void test_time_expression_parser () {
    var chrono = new Chrono.Core ();
    
    // Test in 5 minutes
    print ("Testing: 'in 5 minutes'\n");
    var result = chrono.parse ("in 5 minutes");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    
    // Test in 2 hours
    print ("Testing: 'in 2 hours'\n");
    result = chrono.parse ("in 2 hours");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    
    // Test 3 days from now
    print ("Testing: '3 days from now'\n");
    result = chrono.parse ("3 days from now");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
}

void test_datetime_combo_parser () {
    var chrono = new Chrono.Core ();
    
    // Test tomorrow at 3pm
    print ("Testing: 'tomorrow at 3pm'\n");
    var result = chrono.parse ("tomorrow at 3pm");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 15);
    
    // Test today at 9:30am
    print ("Testing: 'today at 9:30am'\n");
    result = chrono.parse ("today at 9:30am");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_hour () == 9);
    assert (result.date.get_minute () == 30);
    
    // Test March 15 at 14:30
    print ("Testing: 'March 15 at 14:30'\n");
    result = chrono.parse ("March 15 at 14:30");
    assert (result != null);
    print ("  Result: %s\n", result.date.format ("%Y-%m-%d %H:%M"));
    print ("---\n");
    assert (result.date.get_month () == 3);
    assert (result.date.get_day_of_month () == 15);
    assert (result.date.get_hour () == 14);
    assert (result.date.get_minute () == 30);
}

void test_recurrence_parser () {
    var chrono = new Chrono.Core ();
    
    print ("Testing: 'every day'\n");
    var result = chrono.parse ("every day", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s\n---\n", result.recurrence.recurrence_type.to_string ());
    
    print ("Testing: 'daily'\n");
    result = chrono.parse ("daily", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s\n---\n", result.recurrence.recurrence_type.to_string ());
    
    print ("Testing: 'every morning'\n");
    result = chrono.parse ("every morning", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s, Hour: %d\n---\n", result.recurrence.recurrence_type.to_string (), result.recurrence.hour);
    
    print ("Testing: 'every weekday'\n");
    result = chrono.parse ("every weekday", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s, Days: %d\n---\n", result.recurrence.recurrence_type.to_string (), result.recurrence.days_of_week.size);
    
    print ("Testing: 'every weekend'\n");
    result = chrono.parse ("every weekend", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s\n---\n", result.recurrence.recurrence_type.to_string ());
    
    print ("Testing: 'every 27th'\n");
    result = chrono.parse ("every 27th", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s, Day: %d\n---\n", result.recurrence.recurrence_type.to_string (), result.recurrence.day_of_month);
    
    print ("Testing: 'every last day'\n");
    result = chrono.parse ("every last day", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s, Last: %s\n---\n", result.recurrence.recurrence_type.to_string (), result.recurrence.last_day.to_string ());
    
    print ("Testing: 'every jan 27th'\n");
    result = chrono.parse ("every jan 27th", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s, Month: %d, Day: %d\n---\n", result.recurrence.recurrence_type.to_string (), result.recurrence.month_of_year, result.recurrence.day_of_month);
    
    print ("Testing: 'every hour'\n");
    result = chrono.parse ("every hour", true);
    assert (result != null && result.recurrence != null);
    print ("  Type: %s\n---\n", result.recurrence.recurrence_type.to_string ());
}

void test_upcoming_year () {
    var today = new DateTime.local (2026, 12, 11, 18, 30, 0);

    // Already passed this year: next year.
    assert (Chrono.upcoming_year (1, 12, today) == 2027);
    assert (Chrono.upcoming_year (12, 10, today) == 2027);
    // Today and later: this year, whatever the time.
    assert (Chrono.upcoming_year (12, 11, today) == 2026);
    assert (Chrono.upcoming_year (12, 25, today) == 2026);
    // A whole month counts as upcoming during that month.
    assert (Chrono.upcoming_year (12, 0, today) == 2026);
    assert (Chrono.upcoming_year (1, 0, today) == 2027);
    // 29 February: the next leap year.
    assert (Chrono.upcoming_year (2, 29, today) == 2028);
    assert (Chrono.upcoming_year (2, 29, new DateTime.local (2028, 3, 1, 0, 0, 0)) == 2032);
}

// Dates without a year are never before today; a written year is kept.
void test_dates_without_year () {
    var chrono = new Chrono.Core ();
    var now = new DateTime.now_local ();
    var today = new DateTime.local (now.get_year (), now.get_month (), now.get_day_of_month (), 0, 0, 0);

    string[] inputs = { "jan 12", "12 jan", "dec 1", "january", "1/12", "12/1" };
    foreach (string input in inputs) {
        var result = chrono.parse (input);
        assert (result != null);
        if (input != "january") {
            assert (result.date.compare (today) >= 0);
        }
    }

    var spanish = new Chrono.Core ("es");
    var result = spanish.parse ("12 de enero");
    assert (result != null);
    assert (result.date.compare (today) >= 0);

    result = chrono.parse ("jan 12 2020");
    assert (result != null);
    assert (result.date.get_year () == 2020);
}

void assert_date_time (Chrono.ParseResult? result, int month, int day, int hour, int minute) {
    assert (result != null && result.date != null);
    assert (result.date.get_month () == month);
    assert (result.date.get_day_of_month () == day);
    assert (result.date.get_hour () == hour);
    assert (result.date.get_minute () == minute);
}

// A date and a time next to each other, without "at" in between.
void test_date_next_to_time () {
    var chrono = new Chrono.Core ();

    // The issue: the time alone used to win, for today.
    var result = chrono.parse ("jan 12 2027 10:20");
    assert_date_time (result, 1, 12, 10, 20);
    assert (result.date.get_year () == 2027);
    assert (result.matched_text == "jan 12 2027 10:20");

    // "10" is the start of the time, not the year 2010.
    result = chrono.parse ("jan 12 10:20");
    assert_date_time (result, 1, 12, 10, 20);
    assert (result.date.get_year () != 2010);

    result = chrono.parse ("12 jan 11am");
    assert_date_time (result, 1, 12, 11, 0);

    result = chrono.parse ("jan 12, 10:20");
    assert_date_time (result, 1, 12, 10, 20);

    // Only the date and the time are matched, so the rest of the title stays.
    result = chrono.parse ("Call mom tomorrow 3pm");
    assert (result != null);
    assert (result.date.get_hour () == 15);
    assert (result.matched_text == "tomorrow 3pm");

    result = chrono.parse ("Call mom tomorrow at 3pm");
    assert (result != null);
    assert (result.date.get_hour () == 15);
    assert (result.matched_text == "tomorrow at 3pm");

    // Time before the date.
    result = chrono.parse ("10:20 jan 12");
    assert_date_time (result, 1, 12, 10, 20);
    assert (result.matched_text == "10:20 jan 12");

    // Slash dates.
    var slash = chrono.parse ("25/12 10:20");
    assert_date_time (slash, 12, 25, 10, 20);

    // "at" with other words between the date and the time still works, as before.
    result = chrono.parse ("tomorrow meeting at 3pm");
    assert (result != null);
    assert (result.date.get_hour () == 15);
}

// Midnight of the date @days from today.
GLib.DateTime days_from_today (int days) {
    var date = new GLib.DateTime.now_local ().add_days (days);
    return new GLib.DateTime.local (date.get_year (), date.get_month (), date.get_day_of_month (), 0, 0, 0);
}

void assert_same_day (GLib.DateTime? date, GLib.DateTime expected) {
    assert (date != null);
    assert (date.get_year () == expected.get_year ());
    assert (date.get_day_of_year () == expected.get_day_of_year ());
}

void test_next_weekday () {
    // Wednesday 14 October 2026, in the afternoon.
    var wednesday = new GLib.DateTime.local (2026, 10, 14, 15, 30, 0);

    // Friday is two days later; Monday is in the next week.
    assert_same_day (Chrono.next_weekday (wednesday, 5), new GLib.DateTime.local (2026, 10, 16, 0, 0, 0));
    assert_same_day (Chrono.next_weekday (wednesday, 1), new GLib.DateTime.local (2026, 10, 19, 0, 0, 0));

    // The same weekday is a week later, unless today counts.
    assert_same_day (Chrono.next_weekday (wednesday, 3), new GLib.DateTime.local (2026, 10, 21, 0, 0, 0));
    assert_same_day (Chrono.next_weekday (wednesday, 3, true), new GLib.DateTime.local (2026, 10, 14, 0, 0, 0));

    // The time is dropped.
    assert (Chrono.next_weekday (wednesday, 5).get_hour () == 0);

    // Across the end of a month and of a year.
    var thursday = new GLib.DateTime.local (2026, 12, 31, 9, 0, 0);
    assert_same_day (Chrono.next_weekday (thursday, 1), new GLib.DateTime.local (2027, 1, 4, 0, 0, 0));
}

void test_weekday_parser () {
    var chrono = new Chrono.Core ();
    int today = new GLib.DateTime.now_local ().get_day_of_week ();

    // Days until the next Friday after today: 1 to 7.
    int to_friday = (5 - today + 7) % 7;
    if (to_friday == 0) {
        to_friday = 7;
    }

    var result = chrono.parse ("Call mom friday");
    assert (result != null);
    assert_same_day (result.date, days_from_today (to_friday));
    assert (result.matched_text == "friday");

    result = chrono.parse ("Call mom on Friday");
    assert (result != null);
    assert_same_day (result.date, days_from_today (to_friday));
    assert (result.matched_text == "on Friday");

    result = chrono.parse ("Call mom next friday");
    assert (result != null);
    assert_same_day (result.date, days_from_today (to_friday));
    assert (result.matched_text == "next friday");

    // "this" is today on that weekday.
    result = chrono.parse ("Call mom this friday");
    assert (result != null);
    assert_same_day (result.date, days_from_today (to_friday % 7));
    assert (result.matched_text == "this friday");

    // The issue: the time alone used to win, for today.
    result = chrono.parse ("Call mom next monday at 3pm");
    assert (result != null);
    assert (result.date.get_day_of_week () == 1);
    assert (result.date.get_hour () == 15);
    assert (result.matched_text == "next monday at 3pm");

    result = chrono.parse ("monday 10:20");
    assert (result != null);
    assert (result.date.get_day_of_week () == 1);
    assert (result.date.get_hour () == 10);
    assert (result.date.get_minute () == 20);

    // Not part of another word, and no abbreviations.
    assert (chrono.parse ("Read Mondays newsletter") == null);
    assert (chrono.parse ("Go out in the sun") == null);
}

void main (string[] args) {
    Test.init (ref args);
    Test.add_func ("/chrono/next_weekday", test_next_weekday);
    Test.add_func ("/chrono/weekday_parser", test_weekday_parser);
    Test.add_func ("/chrono/date_next_to_time", test_date_next_to_time);
    Test.add_func ("/chrono/upcoming_year", test_upcoming_year);
    Test.add_func ("/chrono/dates_without_year", test_dates_without_year);
    
    Test.add_func ("/chrono/iso_parser", test_iso_parser);
    Test.add_func ("/chrono/slash_parser", test_slash_parser);
    Test.add_func ("/chrono/slash_parser_order", test_slash_parser_order);
    Test.add_func ("/chrono/time_parser", test_time_parser);
    Test.add_func ("/chrono/casual_date_parser", test_casual_date_parser);
    Test.add_func ("/chrono/casual_time_parser", test_casual_time_parser);
    Test.add_func ("/chrono/month_name_parser", test_month_name_parser);
    Test.add_func ("/chrono/relative_date_parser", test_relative_date_parser);
    Test.add_func ("/chrono/time_expression_parser", test_time_expression_parser);
    Test.add_func ("/chrono/datetime_combo_parser", test_datetime_combo_parser);
    Test.add_func ("/chrono/recurrence_parser", test_recurrence_parser);
    
    Test.run ();
}
