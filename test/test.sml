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

    val () = section "historical rules (expected values from tzdata)"
    fun at z (y, m, d, h) =
      let val i = {year=y,month=m,day=d,hour=h,minute=30}
      in Int.toString (T.offsetMinutes z i) ^ (if T.isDst z i then " dst " else " std ")
         ^ T.abbreviation z i end
    fun hist z (date as (y, m, d, h)) expected =
      checkString (z ^ " " ^ String.concatWith "-" (List.map Int.toString [y, m, d, h]))
                  (expected, at z date)
    val () = hist "America/New_York" (2006,3,20,12) "~300 std EST"
    val () = hist "America/New_York" (2006,4,2,1) "~300 std EST"
    val () = hist "America/New_York" (2006,4,2,3) "~240 dst EDT"
    val () = hist "America/New_York" (2006,10,29,12) "~300 std EST"
    val () = hist "America/New_York" (2007,3,11,3) "~240 dst EDT"
    val () = hist "America/New_York" (1986,4,26,12) "~300 std EST"
    val () = hist "America/New_York" (1986,4,27,12) "~240 dst EDT"
    val () = hist "America/New_York" (1987,4,5,12) "~240 dst EDT"
    val () = hist "America/New_York" (1987,4,4,12) "~300 std EST"
    val () = hist "America/New_York" (1975,2,22,12) "~300 std EST"
    val () = hist "America/New_York" (1975,2,23,12) "~240 dst EDT"
    val () = hist "America/New_York" (1974,1,5,12) "~300 std EST"
    val () = hist "America/New_York" (1974,1,6,12) "~240 dst EDT"
    val () = hist "America/New_York" (1973,4,28,12) "~300 std EST"
    val () = hist "America/New_York" (1973,4,29,12) "~240 dst EDT"
    val () = hist "Europe/London" (1970,1,15,12) "60 std BST"
    val () = hist "Europe/London" (1971,10,31,1) "60 std BST"
    val () = hist "Europe/London" (1971,10,31,3) "0 std GMT"
    val () = hist "Europe/London" (1972,3,18,12) "0 std GMT"
    val () = hist "Europe/London" (1972,3,19,12) "60 dst BST"
    val () = hist "Europe/London" (1972,10,28,12) "60 dst BST"
    val () = hist "Europe/London" (1972,10,29,12) "0 std GMT"
    val () = hist "Europe/London" (1989,10,28,12) "60 dst BST"
    val () = hist "Europe/London" (1989,10,29,12) "0 std GMT"
    val () = hist "Europe/London" (1990,10,28,12) "0 std GMT"
    val () = hist "Europe/London" (1994,10,22,12) "60 dst BST"
    val () = hist "Europe/London" (1994,10,23,12) "0 std GMT"
    val () = hist "Europe/London" (1995,10,22,12) "0 std GMT"
    val () = hist "Europe/Paris" (1975,7,1,12) "60 std CET"
    val () = hist "Europe/Paris" (1976,3,28,2) "120 dst CEST"
    val () = hist "Europe/Paris" (1976,9,25,12) "120 dst CEST"
    val () = hist "Europe/Paris" (1976,9,26,1) "60 std CET"
    val () = hist "Europe/Paris" (1977,4,2,12) "60 std CET"
    val () = hist "Europe/Paris" (1977,4,3,12) "120 dst CEST"
    val () = hist "Europe/Paris" (1978,9,30,12) "120 dst CEST"
    val () = hist "Europe/Paris" (1978,10,1,12) "60 std CET"
    val () = hist "Europe/Paris" (1995,9,23,12) "120 dst CEST"
    val () = hist "Europe/Paris" (1995,9,24,12) "60 std CET"
    val () = hist "Europe/Berlin" (1979,7,1,12) "60 std CET"
    val () = hist "Europe/Berlin" (1980,4,6,12) "120 dst CEST"
    val () = hist "Europe/Berlin" (1990,10,10,12) "60 std CET"
    val () = hist "Europe/Berlin" (1996,10,26,12) "120 dst CEST"
    val () = hist "Europe/Berlin" (1996,10,27,12) "60 std CET"
    val () = hist "Asia/Shanghai" (1985,7,1,12) "480 std CST"
    val () = hist "Asia/Shanghai" (1986,5,3,12) "480 std CST"
    val () = hist "Asia/Shanghai" (1986,5,4,12) "540 dst CDT"
    val () = hist "Asia/Shanghai" (1988,7,1,12) "540 dst CDT"
    val () = hist "Asia/Shanghai" (1991,9,14,12) "540 dst CDT"
    val () = hist "Asia/Shanghai" (1991,9,15,12) "480 std CST"
    val () = hist "Asia/Shanghai" (1992,7,1,12) "480 std CST"

    val () = section "validFrom"
    fun vf z = case T.validFrom z of NONE => "none" | SOME y => Int.toString y
    val () = checkString "New York" ("1970", vf "America/New_York")
    val () = checkString "Kolkata" ("1946", vf "Asia/Kolkata")
    val () = checkString "Tokyo" ("1952", vf "Asia/Tokyo")
    val () = checkString "UTC has no bound" ("none", vf "UTC")
    val () = checkString "unknown zone" ("none", vf "Mars/Olympus")

    val () = section "years near the 32-bit limit"
    (* the calendar repeats every 400 years: 2000000000 is like 2000, 1717986919 like 2119 *)
    fun big z date = at z date handle Overflow => "Overflow"
    val () = checkString "NY July 2000000000" ("~240 dst EDT", big "America/New_York" (2000000000,7,1,12))
    val () = checkString "NY 2000000000-03-11" ("~300 std EST", big "America/New_York" (2000000000,3,11,12))
    val () = checkString "NY 2000000000-03-12" ("~240 dst EDT", big "America/New_York" (2000000000,3,12,12))
    val () = checkString "Berlin 1717986919" ("120 dst CEST", big "Europe/Berlin" (1717986919,7,1,12))
    val () = checkString "Berlin 2147483647" ("60 std CET", big "Europe/Berlin" (2147483647,1,1,12))
  in Harness.run () end
end
