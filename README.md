# sml-tzdb

[![CI](https://github.com/sjqtentacles/sml-tzdb/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-tzdb/actions/workflows/ci.yml)

UTC-offset lookup for a small, **hand-coded** set of timezones in Standard ML.
Converts a civil timestamp to a UTC offset (in minutes) using simple built-in
DST rules — no system calls, no file I/O, and **not** the full IANA database.

Supported zones: `UTC`, `America/New_York`, `America/Chicago`, `Europe/London`,
`Europe/Paris`, `Asia/Kolkata`, `Asia/Tokyo`, `Asia/Shanghai`. Any other name
falls back to `UTC` (offset 0).

## API sketch

```sml
(* UTC offset in minutes for a given civil instant *)
val off : int = Tzdb.offsetMinutes "America/New_York"
              { year=2024, month=7, day=4, hour=12, minute=0 }
(* -240  (EDT = UTC-4, expressed as -240 minutes) *)

(* Human-readable offset string *)
val s : string = Tzdb.utcOffset "Europe/London"
               { year=2024, month=12, day=25, hour=9, minute=0 }
(* "+00:00" *)

val s2 : string = Tzdb.utcOffset "Asia/Kolkata"
                { year=2024, month=1, day=1, hour=0, minute=0 }
(* "+05:30" *)
```

## Types

```sml
type zone    = string   (* IANA zone name, e.g. "America/Chicago" *)
type instant = { year : int, month : int, day : int,
                 hour : int, minute : int }
```

## Known limitations

- **Not the IANA database.** Only the handful of zones listed above are known,
  and their rules are hand-coded, not loaded from `tzdata`. Historical rule
  changes and zones not in the list are not represented.
- **Approximate DST transitions.** US DST is approximated as 2nd-Sunday-March to
  1st-Sunday-November and EU DST as last-Sunday-March to last-Sunday-October,
  using day-of-month thresholds rather than true weekday calculation. Offsets a
  day or two around a transition boundary may be off.
- Fixed-offset zones (`Asia/Kolkata` +05:30, `Asia/Tokyo` +09:00,
  `Asia/Shanghai` +08:00, `UTC`) have no DST and are always exact.
- Civil instants are interpreted as **wall-clock time** in the given zone.
  DST-gap/fold ambiguity is not disambiguated.
- Zone names are case-sensitive; unknown zones return 0 (UTC) rather than
  raising. `month` is 1-indexed (January = 1).

## Installing with smlpkg

```sh
smlpkg add github.com/sjqtentacles/sml-tzdb
smlpkg sync
```

Reference from your `.mlb`:

```
lib/github.com/sjqtentacles/sml-tzdb/tzdb.mlb
```

## Building and testing

```sh
make test        # MLton
make test-poly   # Poly/ML
make all-tests   # both
make clean
```

## Project layout

```
sml.pkg
Makefile
lib/github.com/sjqtentacles/sml-tzdb/
  tzdb.sig     TZDB signature
  tzdb.sml     compiled timezone rules + offset lookup
  tzdb.mlb
test/
  test.sml     known-city offset tests (winter and summer)
```

## License

MIT. See [LICENSE](LICENSE).
