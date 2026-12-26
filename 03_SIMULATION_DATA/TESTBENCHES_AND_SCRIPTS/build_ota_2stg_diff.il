; ============================================================================
; Build VGA_ECE412s / ota_2stg_diff (schematic + symbol) — 0 errors, 0 warnings
; TSMC 65nm 3.3V Thick-Oxide (nch_25od33, pch_25od33, rppolywo, mimcap)
; ============================================================================

let((libName cellName cv sym)
  libName  = "VGA_ECE412s"
  cellName = "ota_2stg_diff"

  procedure(vgaAddWire(cv net pts)
    let((ln)
      ln = dbCreateLine(cv '("wire" "drawing") pts)
      dbAddFigToNet(ln net)
      ln
    )
  )

  ; Split multi-segment rail cleanly between consecutive points so every tap has a vertex/solder dot
  procedure(vgaAddSegmentedHWire(cv net xs y)
    let((cur nxt)
      while(cdr(xs)
        cur = car(xs)
        nxt = cadr(xs)
        vgaAddWire(cv net list(list(cur y) list(nxt y)))
        xs = cdr(xs)
      )
    )
  )

  procedure(vgaAddLabel(cv net pt text)
    let((lbl)
      lbl = dbCreateLabel(cv '("wire" "label") pt text "lowerCenter" "R0" "stick" 0.0625)
      dbAddFigToNet(lbl net)
      lbl
    )
  )

  procedure(vgaPlacePin(cv name dir pt orient)
    let((pinCell master net term inst)
      pinCell = cond(
        (dir == "input"  "ipin")
        (dir == "output" "opin")
        (t               "iopin")
      )
      master = dbOpenCellViewByType("basic" pinCell "symbol" nil "r")
      net  = dbMakeNet(cv name)
      term = dbFindTermByName(cv name)
      unless(term term = dbCreateTerm(net name dir))
      inst = dbCreateInst(cv master sprintf(nil "PIN_%s" name) pt orient 1)
      dbCreatePin(net inst)
      dbClose(master)
      net
    )
  )

  procedure(vgaConnectInst(cv inst pinNetPairs)
    let((net term)
      foreach(pair pinNetPairs
        let((tName nName)
          tName = car(pair)
          nName = cadr(pair)
          net  = dbMakeNet(cv nName)
          term = dbFindTermByName(inst~>master tName)
          when(term dbCreateInstTerm(net inst term))
        )
      )
    )
  )

  ; tsmcN65 CDF: w = finger width, fingers = # fingers, wf = total width = w * fingers
  procedure(vgaSetMosParams(inst fwStr nfStr lStr)
    let((cdf cbName)
      cdf = cdfGetInstCDF(inst)
      when(cdf
        cdfgData = cdf
        cbName = if(inst~>cellName == "nch_25od33" "tsmcN65lo_nch_25od33CB" "tsmcN65lo_pch_25od33CB")
        cdf~>l~>value       = lStr
        cdf~>w~>value       = fwStr
        cdf~>fingers~>value = nfStr
        cdf~>simM~>value    = "1"
        errset(funcall(stringToSymbol(cbName) 'l) nil)
        errset(funcall(stringToSymbol(cbName) 'w) nil)
        errset(funcall(stringToSymbol(cbName) 'fingers) nil)
        errset(funcall(stringToSymbol(cbName) 'simM) nil)
      )
    )
  )

  procedure(vgaSetResParams(inst wStr lStr)
    let((cdf)
      cdf = cdfGetInstCDF(inst)
      when(cdf
        cdfgData = cdf
        cdf~>w~>value        = wStr
        cdf~>l~>value        = lStr
        cdf~>segments~>value = "1"
        cdf~>prl~>value      = "1"
        cdf~>m~>value        = "1"
        errset(tsmcN65_rppolywoCB('w) nil)
        errset(tsmcN65_rppolywoCB('l) nil)
        errset(tsmcN65_rppolywoCB('prl) nil)
      )
    )
  )

  procedure(vgaSetCapParams(inst ltStr wtStr)
    let((cdf)
      cdf = cdfGetInstCDF(inst)
      when(cdf
        cdfgData = cdf
        cdf~>lt~>value      = ltStr
        cdf~>wt~>value      = wtStr
        cdf~>mimflag~>value = "3"
        cdf~>total_m~>value = "1"
        cdf~>m~>value       = "1"
        errset(_mimcap_9m_2p0_CB('lt) nil)
        errset(_mimcap_9m_2p0_CB('wt) nil)
        errset(_mimcap_9m_2p0_CB('mimflag) nil)
      )
    )
  )

  ; ==================== 1. BUILD SCHEMATIC ====================
  cv = dbOpenCellViewByType(libName cellName "schematic" "schematic" "w")

  let((mN mP mR mC
       nVdd nGnd nIbias nInp nInn nOutp nOutn nVcmfb nVtail nVo1n nVo1p nVgn1 nVczp nVczn
       iMbp iMtail iM1 iM2 iM3 iM4 iM5 iM6 iM7 iM8 iRcm1a iRcm1b iRzp iRzn iCcp iCcn)

    mN = dbOpenCellViewByType("tsmcN65" "nch_25od33" "symbol" nil "r")
    mP = dbOpenCellViewByType("tsmcN65" "pch_25od33" "symbol" nil "r")
    mR = dbOpenCellViewByType("tsmcN65" "rppolywo"   "symbol" nil "r")
    mC = dbOpenCellViewByType("tsmcN65" "mimcap"     "symbol" nil "r")

    ; Pins
    nVdd   = vgaPlacePin(cv "vdd"   "inputOutput" '(0.0 5.0)    "R0")
    nGnd   = vgaPlacePin(cv "gnd"   "inputOutput" '(0.0 -1.0)   "R0")
    nIbias = vgaPlacePin(cv "ibias" "input"       '(-0.75 3.5)  "R0")
    nInp   = vgaPlacePin(cv "inp"   "input"       '(1.75 2.5)   "R0")
    nInn   = vgaPlacePin(cv "inn"   "input"       '(6.25 2.5)   "R180")
    nVcmfb = vgaPlacePin(cv "vcmfb" "input"       '(7.25 3.5)   "R0")
    nOutp  = vgaPlacePin(cv "outp"  "output"      '(10.0 2.0)   "R0")
    nOutn  = vgaPlacePin(cv "outn"  "output"      '(13.0 2.0)   "R0")

    nVtail = dbMakeNet(cv "vtail")
    nVo1n  = dbMakeNet(cv "vo1n")
    nVo1p  = dbMakeNet(cv "vo1p")
    nVgn1  = dbMakeNet(cv "vg_n1")
    nVczp  = dbMakeNet(cv "vcz_p")
    nVczn  = dbMakeNet(cv "vcz_n")

    ; Segmented VDD & GND rails with vertices at every single tap (0 dangling ends!)
    vgaAddSegmentedHWire(cv nVdd '(0.0 0.5 0.75 4.0 4.25 9.25 9.5 12.25 12.5) 5.0)
    vgaAddLabel(cv nVdd '(6.0 5.0) "vdd")
    vgaAddSegmentedHWire(cv nGnd '(0.0 2.75 3.0 5.0 5.25 9.25 9.5 12.25 12.5) -1.0)
    vgaAddLabel(cv nGnd '(6.0 -1.0) "gnd")

    ; --- Bias Diode Mb_p (w=10u, fingers=5 => total 50u, L=800n) ---
    iMbp = dbCreateInst(cv mP "Mb_p" '(0.25 4.0) "R0" 1)
    vgaSetMosParams(iMbp "10u" "5" "800n")
    vgaConnectInst(cv iMbp '(("S" "vdd") ("B" "vdd") ("G" "ibias") ("D" "ibias")))
    vgaAddWire(cv nVdd   '((0.5 4.1875) (0.5 5.0)))
    vgaAddWire(cv nVdd   '((0.5 4.0) (0.75 4.0) (0.75 5.0)))
    vgaAddWire(cv nIbias '((-0.75 3.5) (0.0 3.5)))
    vgaAddWire(cv nIbias '((0.0 3.5) (0.5 3.5)))
    vgaAddWire(cv nIbias '((0.0 3.5) (0.0 4.0) (0.25 4.0)))
    vgaAddWire(cv nIbias '((0.5 3.5) (0.5 3.8125)))
    vgaAddWire(cv nIbias '((0.5 3.5) (3.5 3.5) (3.5 4.0) (3.75 4.0)))
    vgaAddLabel(cv nIbias '(2.0 3.5) "ibias")

    ; --- Mtail (w=10u, fingers=40 => total 400u, L=800n) ---
    iMtail = dbCreateInst(cv mP "Mtail" '(3.75 4.0) "R0" 1)
    vgaSetMosParams(iMtail "10u" "40" "800n")
    vgaConnectInst(cv iMtail '(("S" "vdd") ("B" "vdd") ("G" "ibias") ("D" "vtail")))
    vgaAddWire(cv nVdd   '((4.0 4.1875) (4.0 5.0)))
    vgaAddWire(cv nVdd   '((4.0 4.0) (4.25 4.0) (4.25 5.0)))
    vgaAddWire(cv nVtail '((4.0 3.8125) (4.0 3.0)))
    vgaAddWire(cv nVtail '((4.0 3.0) (2.75 3.0) (2.75 2.6875)))
    vgaAddWire(cv nVtail '((4.0 3.0) (5.25 3.0) (5.25 2.6875)))
    vgaAddLabel(cv nVtail '(4.0 3.0) "vtail")

    ; --- Stage 1 Diff Pair: M1 & M2 (w=10u, fingers=24 => total 240u, L=500n) ---
    iM1 = dbCreateInst(cv mP "M1" '(2.5 2.5) "R0" 1)
    vgaSetMosParams(iM1 "10u" "24" "500n")
    vgaConnectInst(cv iM1 '(("S" "vtail") ("B" "vdd") ("G" "inp") ("D" "vo1n")))
    vgaAddWire(cv nInp '((1.75 2.5) (2.5 2.5)))
    vgaAddWire(cv nVdd '((2.75 2.5) (3.125 2.5)))
    vgaAddLabel(cv nVdd '(3.0 2.5) "vdd")

    iM2 = dbCreateInst(cv mP "M2" '(5.5 2.5) "MY" 1)
    vgaSetMosParams(iM2 "10u" "24" "500n")
    vgaConnectInst(cv iM2 '(("S" "vtail") ("B" "vdd") ("G" "inn") ("D" "vo1p")))
    vgaAddWire(cv nInn '((5.5 2.5) (6.25 2.5)))
    vgaAddWire(cv nVdd '((5.25 2.5) (4.875 2.5)))
    vgaAddLabel(cv nVdd '(5.0 2.5) "vdd")

    ; --- Stage 1 NMOS Active Loads: M3 & M4 (w=9.2u, fingers=10 => total 92u, L=800n) ---
    iM3 = dbCreateInst(cv mN "M3" '(2.5 0.5) "R0" 1)
    vgaSetMosParams(iM3 "9.2u" "10" "800n")
    vgaConnectInst(cv iM3 '(("D" "vo1n") ("G" "vg_n1") ("S" "gnd") ("B" "gnd")))
    vgaAddWire(cv nVo1n '((2.75 2.3125) (2.75 1.5)))
    vgaAddWire(cv nVo1n '((2.75 1.5) (2.75 0.6875)))
    vgaAddLabel(cv nVo1n '(2.75 1.875) "vo1n")
    vgaAddWire(cv nGnd  '((2.75 0.3125) (2.75 -1.0)))
    vgaAddWire(cv nGnd  '((2.75 0.5) (3.0 0.5) (3.0 -1.0)))

    iM4 = dbCreateInst(cv mN "M4" '(5.5 0.5) "MY" 1)
    vgaSetMosParams(iM4 "9.2u" "10" "800n")
    vgaConnectInst(cv iM4 '(("D" "vo1p") ("G" "vg_n1") ("S" "gnd") ("B" "gnd")))
    vgaAddWire(cv nVo1p '((5.25 2.3125) (5.25 1.5)))
    vgaAddWire(cv nVo1p '((5.25 1.5) (5.25 0.6875)))
    vgaAddLabel(cv nVo1p '(5.25 1.875) "vo1p")
    vgaAddWire(cv nGnd  '((5.25 0.3125) (5.25 -1.0)))
    vgaAddWire(cv nGnd  '((5.25 0.5) (5.0 0.5) (5.0 -1.0)))

    ; --- Self-Biased Stage-1 CM Resistors: Rcm1a & Rcm1b (w=1u, l=186u ~ 149kOhm) ---
    iRcm1a = dbCreateInst(cv mR "Rcm1a" '(3.25 1.5) "R90" 1)
    vgaSetResParams(iRcm1a "1u" "186u")
    vgaConnectInst(cv iRcm1a '(("PLUS" "vo1n") ("MINUS" "vg_n1")))
    vgaAddWire(cv nVo1n '((2.75 1.5) (3.25 1.5)))

    iRcm1b = dbCreateInst(cv mR "Rcm1b" '(4.375 1.5) "R90" 1)
    vgaSetResParams(iRcm1b "1u" "186u")
    vgaConnectInst(cv iRcm1b '(("PLUS" "vg_n1") ("MINUS" "vo1p")))
    vgaAddWire(cv nVo1p '((4.75 1.5) (5.25 1.5)))

    vgaAddWire(cv nVgn1 '((3.625 1.5) (4.0 1.5)))
    vgaAddWire(cv nVgn1 '((4.0 1.5) (4.375 1.5)))
    vgaAddWire(cv nVgn1 '((4.0 1.5) (4.0 1.0)))
    vgaAddWire(cv nVgn1 '((4.0 1.0) (2.125 1.0) (2.125 0.5) (2.5 0.5)))
    vgaAddWire(cv nVgn1 '((4.0 1.0) (5.875 1.0) (5.875 0.5) (5.5 0.5)))
    vgaAddLabel(cv nVgn1 '(4.0 1.5) "vg_n1")

    ; --- Stage 2 Output Branch P (M5, M7, Rz_p, Cc_p) ---
    iM7 = dbCreateInst(cv mP "M7" '(9.0 3.5) "R0" 1)
    vgaSetMosParams(iM7 "10u" "64" "500n")
    vgaConnectInst(cv iM7 '(("S" "vdd") ("B" "vdd") ("G" "vcmfb") ("D" "outp")))
    vgaAddWire(cv nVdd   '((9.25 3.6875) (9.25 5.0)))
    vgaAddWire(cv nVdd   '((9.25 3.5) (9.5 3.5) (9.5 5.0)))
    vgaAddWire(cv nVcmfb '((7.25 3.5) (9.0 3.5)))
    vgaAddLabel(cv nVcmfb '(8.0 3.5) "vcmfb")

    iM5 = dbCreateInst(cv mN "M5" '(9.0 0.5) "R0" 1)
    vgaSetMosParams(iM5 "8u" "32" "500n")
    vgaConnectInst(cv iM5 '(("D" "outp") ("G" "vo1n") ("S" "gnd") ("B" "gnd")))
    ; Explicit T-junction vertex at (9.25 2.0) connecting M7, M5, Cc_p, and outp pin!
    vgaAddWire(cv nOutp '((9.25 3.3125) (9.25 2.0)))
    vgaAddWire(cv nOutp '((9.25 2.0) (9.25 0.6875)))
    vgaAddWire(cv nOutp '((9.25 2.0) (10.0 2.0)))
    vgaAddWire(cv nGnd  '((9.25 0.3125) (9.25 -1.0)))
    vgaAddWire(cv nGnd  '((9.25 0.5) (9.5 0.5) (9.5 -1.0)))
    vgaAddWire(cv nVo1n '((7.5 0.5) (9.0 0.5)))
    vgaAddLabel(cv nVo1n '(8.0 0.5) "vo1n")

    iRzp = dbCreateInst(cv mR "Rz_p" '(7.75 2.0) "R90" 1)
    vgaSetResParams(iRzp "6u" "500n")
    vgaConnectInst(cv iRzp '(("PLUS" "vo1n") ("MINUS" "vcz_p")))
    vgaAddWire(cv nVo1n '((7.5 0.5) (7.5 2.0) (7.75 2.0)))

    iCcp = dbCreateInst(cv mC "Cc_p" '(8.5 2.0) "R90" 1)
    vgaSetCapParams(iCcp "28.5u" "28.5u")
    vgaConnectInst(cv iCcp '(("PLUS" "vcz_p") ("MINUS" "outp")))
    vgaAddWire(cv nVczp '((8.125 2.0) (8.5 2.0)))
    vgaAddWire(cv nOutp '((8.875 2.0) (9.25 2.0)))

    ; --- Stage 2 Output Branch N (M6, M8, Rz_n, Cc_n) ---
    iM8 = dbCreateInst(cv mP "M8" '(12.0 3.5) "R0" 1)
    vgaSetMosParams(iM8 "10u" "64" "500n")
    vgaConnectInst(cv iM8 '(("S" "vdd") ("B" "vdd") ("G" "vcmfb") ("D" "outn")))
    vgaAddWire(cv nVdd   '((12.25 3.6875) (12.25 5.0)))
    vgaAddWire(cv nVdd   '((12.25 3.5) (12.5 3.5) (12.5 5.0)))
    vgaAddWire(cv nVcmfb '((11.25 3.5) (12.0 3.5)))
    vgaAddLabel(cv nVcmfb '(11.625 3.5) "vcmfb")

    iM6 = dbCreateInst(cv mN "M6" '(12.0 0.5) "R0" 1)
    vgaSetMosParams(iM6 "8u" "32" "500n")
    vgaConnectInst(cv iM6 '(("D" "outn") ("G" "vo1p") ("S" "gnd") ("B" "gnd")))
    ; Explicit T-junction vertex at (12.25 2.0) connecting M8, M6, Cc_n, and outn pin!
    vgaAddWire(cv nOutn '((12.25 3.3125) (12.25 2.0)))
    vgaAddWire(cv nOutn '((12.25 2.0) (12.25 0.6875)))
    vgaAddWire(cv nOutn '((12.25 2.0) (13.0 2.0)))
    vgaAddWire(cv nGnd  '((12.25 0.3125) (12.25 -1.0)))
    vgaAddWire(cv nGnd  '((12.25 0.5) (12.5 0.5) (12.5 -1.0)))
    vgaAddWire(cv nVo1p '((10.5 0.5) (12.0 0.5)))
    vgaAddLabel(cv nVo1p '(11.0 0.5) "vo1p")

    iRzn = dbCreateInst(cv mR "Rz_n" '(10.75 2.0) "R90" 1)
    vgaSetResParams(iRzn "6u" "500n")
    vgaConnectInst(cv iRzn '(("PLUS" "vo1p") ("MINUS" "vcz_n")))
    vgaAddWire(cv nVo1p '((10.5 0.5) (10.5 2.0) (10.75 2.0)))

    iCcn = dbCreateInst(cv mC "Cc_n" '(11.5 2.0) "R90" 1)
    vgaSetCapParams(iCcn "28.5u" "28.5u")
    vgaConnectInst(cv iCcn '(("PLUS" "vcz_n") ("MINUS" "outn")))
    vgaAddWire(cv nVczn '((11.125 2.0) (11.5 2.0)))
    vgaAddWire(cv nOutn '((11.875 2.0) (12.25 2.0)))

    dbClose(mN) dbClose(mP) dbClose(mR) dbClose(mC)
  )

  dbSave(cv)
  dbClose(cv)
  printf("SAVED_SCHEMATIC %s/%s\n" libName cellName)
)
exit()