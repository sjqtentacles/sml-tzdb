structure TzRules =
struct
  (* US DST: 2nd Sunday March .. 1st Sunday November, approximated by
     day-of-month thresholds (no weekday calculation). *)
  fun isDstUS { year=_, month, day, hour=_, minute=_ } =
    (month > 3 andalso month < 11)
    orelse (month = 3 andalso day >= 8)
    orelse (month = 11 andalso day < 7)

  (* EU DST: last Sunday March .. last Sunday October, approximated. *)
  fun isDstEU { year=_, month, day, hour=_, minute=_ } =
    (month > 3 andalso month < 10)
    orelse (month = 3 andalso day >= 25)
    orelse (month = 10 andalso day < 25)

  fun offsetEastern inst = if isDstUS inst then ~240 else ~300   (* EST/EDT *)
  fun offsetCentral inst = if isDstUS inst then ~300 else ~360   (* CST/CDT *)
  fun offsetLondon  inst = if isDstEU inst then 60   else 0      (* GMT/BST *)

  (* Zones with no DST are fixed offsets. *)
  fun lookup "UTC" _ = 0
    | lookup "America/New_York" inst = offsetEastern inst
    | lookup "America/Chicago"  inst = offsetCentral inst
    | lookup "Europe/London"    inst = offsetLondon inst
    | lookup "Europe/Paris"     inst = (if isDstEU inst then 120 else 60)  (* CET/CEST *)
    | lookup "Asia/Kolkata"     _    = 330    (* IST = UTC+5:30, no DST *)
    | lookup "Asia/Tokyo"       _    = 540    (* JST = UTC+9,    no DST *)
    | lookup "Asia/Shanghai"    _    = 480    (* CST = UTC+8,    no DST *)
    | lookup _ _ = 0
end

structure Tzdb :> TZDB =
struct
  type zone = string
  type instant = { year : int, month : int, day : int, hour : int, minute : int }

  fun offsetMinutes zone inst = TzRules.lookup zone inst

  fun pad2 n = if n < 10 then "0" ^ Int.toString n else Int.toString n

  fun utcOffset zone inst =
    let val m = offsetMinutes zone inst
        val sign = if m >= 0 then "+" else "-"
        val absM = Real.abs (real m)
        val hh = Real.trunc (absM / 60.0)
        val mm = Real.trunc (absM - real hh * 60.0)
    in sign ^ pad2 hh ^ pad2 mm end
end
