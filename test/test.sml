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
  in Harness.run () end
end
