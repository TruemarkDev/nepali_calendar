---
name: month-length-data
description: Correct or extend the BS month-length table. Use when a BS date converts to the wrong AD date, when a published calendar disagrees with the table, or when adding years.
---

# Month-length data

1. **Source.** Find the published calendar for every month you will change. Record its name, URL and the date you read it. The existing specs use nepalipatro.com.np. Without a source, stop and ask.
2. **Snapshot** the first day of every month before editing, into your scratchpad or another directory outside the repo:

   ```sh
   ruby -I lib -r nepali_calendar -e 'NepaliCalendar::Table::YEARS.each { |y| 1.upto(12) { |m| puts "#{y}-#{m} #{NepaliCalendar::BsDate.new(y, m, 1).to_date}" } }' > <dir>/before.txt
   ```

3. **Edit** `lib/nepali_calendar/month_lengths.rb`.
4. **Spec.** In `spec/conversion_spec.rb`, add or update the published first days, with a comment naming the source and the date read.
5. **Cross-check.** Take the snapshot again as `after.txt` and `diff` the two. A change to one month moves every later month start unless another month in the same year offsets it. Every moved date must be one the source supports. If later years moved and you did not intend it, a year total is wrong.
6. **When adding years**, also update the pinned range and end date in `spec/table_spec.rb`, `spec/conversion_spec.rb` and `spec/legacy_spec.rb`, and search `README.md` and `AGENTS.md` for the old last year.
7. **Changelog.** In `CHANGELOG.md`, say which BS years changed, which AD dates now convert differently, and the source. The two apps may hold dates converted with the old data; tell the owner.
8. **Verify** with `bundle exec rake`. Then run the `calendar-data-checker` subagent on the diff.
