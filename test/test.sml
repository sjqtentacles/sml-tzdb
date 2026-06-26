structure Tests =
struct
  open Harness
  structure T = Tzdb
  fun run () =
  let
    val () = section "UTC offsets across DST"
    val () = checkInt "UTC always 0" (0, T.offsetMinutes "UTC" {year=2024,month=7,day=1,hour=12,minute=0})
    val () = checkInt "NY winter EST -300" (~300, T.offsetMinutes "America/New_York" {year=2024,month=1,day=15,hour=12,minute=0})
    val () = checkInt "NY summer EDT -240" (~240, T.offsetMinutes "America/New_York" {year=2024,month=7,day=15,hour=12,minute=0})
    val () = checkString "offset string winter" ("-0500", T.utcOffset "America/New_York" {year=2024,month=1,day=15,hour=12,minute=0})

    val () = section "fixed-offset zones (no DST)"
    val () = checkInt "Kolkata +330" (330, T.offsetMinutes "Asia/Kolkata" {year=2024,month=1,day=1,hour=0,minute=0})
    val () = checkString "Kolkata string +0530" ("+0530", T.utcOffset "Asia/Kolkata" {year=2024,month=7,day=1,hour=0,minute=0})
    val () = checkInt "Tokyo +540" (540, T.offsetMinutes "Asia/Tokyo" {year=2024,month=6,day=1,hour=0,minute=0})
    val () = checkInt "Shanghai +480" (480, T.offsetMinutes "Asia/Shanghai" {year=2024,month=6,day=1,hour=0,minute=0})

    val () = section "European DST zones"
    val () = checkInt "London winter GMT 0" (0, T.offsetMinutes "Europe/London" {year=2024,month=12,day=25,hour=12,minute=0})
    val () = checkInt "London summer BST +60" (60, T.offsetMinutes "Europe/London" {year=2024,month=7,day=1,hour=12,minute=0})
    val () = checkInt "Paris winter CET +60" (60, T.offsetMinutes "Europe/Paris" {year=2024,month=12,day=25,hour=12,minute=0})
    val () = checkInt "Paris summer CEST +120" (120, T.offsetMinutes "Europe/Paris" {year=2024,month=7,day=1,hour=12,minute=0})

    val () = section "US Central DST"
    val () = checkInt "Chicago winter CST -360" (~360, T.offsetMinutes "America/Chicago" {year=2024,month=1,day=15,hour=12,minute=0})
    val () = checkInt "Chicago summer CDT -300" (~300, T.offsetMinutes "America/Chicago" {year=2024,month=7,day=15,hour=12,minute=0})

    val () = section "unknown zone falls back to UTC"
    val () = checkInt "unknown -> 0" (0, T.offsetMinutes "Mars/Olympus" {year=2024,month=1,day=1,hour=0,minute=0})

    val () = section "exact weekday-based DST boundaries (2024)"
    (* US DST starts 2nd Sunday of March = 2024-03-10 at 02:00 *)
    val () = checkBool "NY 2024-03-10 noon is DST" (true,
                 T.isDst "America/New_York" {year=2024,month=3,day=10,hour=12,minute=0})
    val () = checkBool "NY 2024-03-09 not DST" (false,
                 T.isDst "America/New_York" {year=2024,month=3,day=9,hour=12,minute=0})
    val () = checkInt "NY 2024-03-10 noon offset -240" (~240,
                 T.offsetMinutes "America/New_York" {year=2024,month=3,day=10,hour=12,minute=0})
    (* US DST ends 1st Sunday of November = 2024-11-03 at 02:00 *)
    val () = checkBool "NY 2024-11-03 noon not DST" (false,
                 T.isDst "America/New_York" {year=2024,month=11,day=3,hour=12,minute=0})
    val () = checkBool "NY 2024-11-02 noon is DST" (true,
                 T.isDst "America/New_York" {year=2024,month=11,day=2,hour=12,minute=0})
    (* EU DST: last Sunday March = 2024-03-31, last Sunday Oct = 2024-10-27 *)
    val () = checkBool "London 2024-03-31 noon BST" (true,
                 T.isDst "Europe/London" {year=2024,month=3,day=31,hour=12,minute=0})
    val () = checkBool "London 2024-03-30 noon GMT" (false,
                 T.isDst "Europe/London" {year=2024,month=3,day=30,hour=12,minute=0})

    val () = section "abbreviations"
    val () = checkString "NY winter EST" ("EST",
                 T.abbreviation "America/New_York" {year=2024,month=1,day=15,hour=12,minute=0})
    val () = checkString "NY summer EDT" ("EDT",
                 T.abbreviation "America/New_York" {year=2024,month=7,day=15,hour=12,minute=0})
    val () = checkString "London winter GMT" ("GMT",
                 T.abbreviation "Europe/London" {year=2024,month=12,day=25,hour=12,minute=0})
    val () = checkString "London summer BST" ("BST",
                 T.abbreviation "Europe/London" {year=2024,month=7,day=1,hour=12,minute=0})
    val () = checkString "Paris summer CEST" ("CEST",
                 T.abbreviation "Europe/Paris" {year=2024,month=7,day=1,hour=12,minute=0})
    val () = checkString "Kolkata IST" ("IST",
                 T.abbreviation "Asia/Kolkata" {year=2024,month=7,day=1,hour=12,minute=0})
    val () = checkString "Tokyo JST" ("JST",
                 T.abbreviation "Asia/Tokyo" {year=2024,month=7,day=1,hour=12,minute=0})

    val () = section "zone discovery"
    val () = checkBool "knownZone UTC" (true, T.knownZone "UTC")
    val () = checkBool "knownZone Tokyo" (true, T.knownZone "Asia/Tokyo")
    val () = checkBool "knownZone Mars false" (false, T.knownZone "Mars/Olympus")
    val () = checkBool "listZones has UTC" (true, List.exists (fn z => z = "UTC") (T.listZones ()))
    val () = checkBool "listZones has Tokyo" (true, List.exists (fn z => z = "Asia/Tokyo") (T.listZones ()))
  in Harness.run () end
end
