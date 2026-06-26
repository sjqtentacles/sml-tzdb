(* tzdb.sml — small hand-coded IANA timezone offset table with exact,
   weekday-based DST transitions. *)

structure TzRules =
struct
  (* Sakamoto's algorithm: day of week for a Gregorian date. 0 = Sunday. *)
  fun monthTerm m =
    case m of
        1 => 0 | 2 => 3 | 3 => 2 | 4 => 5 | 5 => 0 | 6 => 3
      | 7 => 5 | 8 => 1 | 9 => 4 | 10 => 6 | 11 => 2 | 12 => 4
      | _ => 0
  fun dayOfWeek (y, m, d) =
    let
      val y' = if m < 3 then y - 1 else y
    in
      (y' + y' div 4 - y' div 100 + y' div 400 + monthTerm m + d) mod 7
    end

  (* day-of-month of the nth Sunday (n>=1) in (year, month) *)
  fun nthSunday (year, month, n) =
    let
      val firstDow = dayOfWeek (year, month, 1)   (* dow of the 1st *)
      (* days to add to reach the first Sunday (dow 0) *)
      val firstSunday = 1 + ((7 - firstDow) mod 7)
    in firstSunday + (n - 1) * 7 end

  fun daysInMonth (year, month) =
    case month of
        1 => 31 | 3 => 31 | 5 => 31 | 7 => 31 | 8 => 31 | 10 => 31 | 12 => 31
      | 4 => 30 | 6 => 30 | 9 => 30 | 11 => 30
      | 2 => if (year mod 4 = 0 andalso year mod 100 <> 0) orelse year mod 400 = 0 then 29 else 28
      | _ => 30

  (* day-of-month of the last Sunday in (year, month) *)
  fun lastSunday (year, month) =
    let
      val dim = daysInMonth (year, month)
      val lastDow = dayOfWeek (year, month, dim)
    in dim - lastDow end

  (* Is (month, day, hour) at or after a transition at (tMonth, tDay, tHour)
     and strictly before the end transition (eMonth, eDay, eHour)?  All times
     are local wall-clock for the comparison. *)
  fun afterOrEq ((month, day, hour), (tm, td, th)) =
    month > tm
    orelse (month = tm andalso day > td)
    orelse (month = tm andalso day = td andalso hour >= th)

  fun beforeT ((month, day, hour), (em, ed, eh)) =
    month < em
    orelse (month = em andalso day < ed)
    orelse (month = em andalso day = ed andalso hour < eh)

  (* US: 2nd Sunday of March 02:00 .. 1st Sunday of November 02:00 *)
  fun isDstUS { year, month, day, hour, minute=_ } =
    let
      val startDay = nthSunday (year, 3, 2)
      val endDay = nthSunday (year, 11, 1)
      val now = (month, day, hour)
    in afterOrEq (now, (3, startDay, 2)) andalso beforeT (now, (11, endDay, 2)) end

  (* EU: last Sunday of March .. last Sunday of October. The switch is at
     01:00 UTC; we compare in local wall-clock at 02:00 for these zones, which
     is correct for any instant not within the transition hour. *)
  fun isDstEU { year, month, day, hour, minute=_ } =
    let
      val startDay = lastSunday (year, 3)
      val endDay = lastSunday (year, 10)
      val now = (month, day, hour)
    in afterOrEq (now, (3, startDay, 2)) andalso beforeT (now, (10, endDay, 2)) end

  datatype dst = Fixed | US | EU

  (* zone -> (standardOffsetMin, dstKind, stdAbbrev, dstAbbrev) *)
  fun info "UTC" = SOME (0, Fixed, "UTC", "UTC")
    | info "America/New_York" = SOME (~300, US, "EST", "EDT")
    | info "America/Chicago"  = SOME (~360, US, "CST", "CDT")
    | info "America/Denver"   = SOME (~420, US, "MST", "MDT")
    | info "America/Los_Angeles" = SOME (~480, US, "PST", "PDT")
    | info "Europe/London"    = SOME (0,   EU, "GMT", "BST")
    | info "Europe/Paris"     = SOME (60,  EU, "CET", "CEST")
    | info "Europe/Berlin"    = SOME (60,  EU, "CET", "CEST")
    | info "Asia/Kolkata"     = SOME (330, Fixed, "IST", "IST")
    | info "Asia/Tokyo"       = SOME (540, Fixed, "JST", "JST")
    | info "Asia/Shanghai"    = SOME (480, Fixed, "CST", "CST")
    | info _ = NONE

  val zones =
    ["UTC", "America/New_York", "America/Chicago", "America/Denver",
     "America/Los_Angeles", "Europe/London", "Europe/Paris", "Europe/Berlin",
     "Asia/Kolkata", "Asia/Tokyo", "Asia/Shanghai"]

  fun dstActive (kind, inst) =
    case kind of Fixed => false | US => isDstUS inst | EU => isDstEU inst

  fun lookup zone inst =
    case info zone of
        NONE => 0
      | SOME (std, kind, _, _) =>
          if dstActive (kind, inst) then std + 60 else std
end

structure Tzdb :> TZDB =
struct
  type zone = string
  type instant = { year : int, month : int, day : int, hour : int, minute : int }

  fun offsetMinutes zone inst = TzRules.lookup zone inst

  fun pad2 n = if n < 10 then "0" ^ Int.toString n else Int.toString n

  fun utcOffset zone inst =
    let
      val m = offsetMinutes zone inst
      val sign = if m >= 0 then "+" else "-"
      val absM = Int.abs m
      val hh = absM div 60
      val mm = absM mod 60
    in sign ^ pad2 hh ^ pad2 mm end

  fun isDst zone inst =
    case TzRules.info zone of
        NONE => false
      | SOME (_, kind, _, _) => TzRules.dstActive (kind, inst)

  fun abbreviation zone inst =
    case TzRules.info zone of
        NONE => "UTC"
      | SOME (_, kind, std, dst) =>
          if TzRules.dstActive (kind, inst) then dst else std

  fun listZones () = TzRules.zones

  fun knownZone zone = Option.isSome (TzRules.info zone)
end
