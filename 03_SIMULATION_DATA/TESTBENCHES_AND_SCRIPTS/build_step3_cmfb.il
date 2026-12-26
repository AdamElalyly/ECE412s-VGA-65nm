; ============================================================================
; Build VGA_ECE412s / cmfb_ota_1stg (schematic + symbol)
;   AND VGA_ECE412s / ota_2stg_full (hierarchical OTA + CMFB schematic + symbol)
; 100% tsmcN65 3.3V Thick-Oxide + kit rppolywo & mimcap
; ============================================================================

let((libName)
  libName = "VGA_ECE412s"

  procedure(v3AddWire(cv net pts)
    let((ln)
      ln = dbCreateLine(cv '("wire" "drawing") pts)
      dbAddFigToNet(ln net)
      ln
    )
  )

  procedure(v3AddSegH(cv net xs y)
    let((a b)
      while(cdr(xs)
        a = car(xs) b = cadr(xs)
        v3AddWire(cv net list(list(a y) list(b y)))
        xs = cdr(xs)
      )
    )
  )

  procedure(v3AddLabel(cv net pt text)
    let((lbl)
      lbl = dbCreateLabel(cv '("wire" "label") pt text "lowerCenter" "R0" "stick" 0.0625)
      dbAddFigToNet(lbl net)
      lbl
    )
  )

  procedure(v3PlacePin(cv name dir pt orient)
    let((pinCell master net term inst)
      pinCell = cond((dir == "input" "ipin") (dir == "output" "opin") (t "iopin"))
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

  procedure(v3Conn(cv inst pairs)
    let((net term)
      foreach(pair pairs
        net  = dbMakeNet(cv cadr(pair))
        term = dbFindTermByName(inst~>master car(pair))
        when(term dbCreateInstTerm(net inst term))
      )
    )
  )

  procedure(v3SetMos(inst fwStr nfStr lStr)
    let((cdf cbName)
      cdf = cdfGetInstCDF(inst)
      when(cdf
        cdfgData = cdf
        cbName = if(inst~>cellName == "nch_25od33" "tsmcN65lo_nch_25od33CB" "tsmcN65lo_pch_25od33CB")
        cdf~>l~>value = lStr cdf~>w~>value = fwStr cdf~>fingers~>value = nfStr cdf~>simM~>value = "1"
        errset(funcall(stringToSymbol(cbName) 'l) nil)
        errset(funcall(stringToSymbol(cbName) 'w) nil)
        errset(funcall(stringToSymbol(cbName) 'fingers) nil)
        errset(funcall(stringToSymbol(cbName) 'simM) nil)
      )
    )
  )

  procedure(v3SetRes(inst wStr lStr)
    let((cdf)
      cdf = cdfGetInstCDF(inst)
      when(cdf
        cdfgData = cdf
        cdf~>w~>value = wStr cdf~>l~>value = lStr cdf~>segments~>value = "1" cdf~>prl~>value = "1" cdf~>m~>value = "1"
        errset(tsmcN65_rppolywoCB('w) nil)
        errset(tsmcN65_rppolywoCB('l) nil)
        errset(tsmcN65_rppolywoCB('prl) nil)
      )
    )
  )

  procedure(v3SetCap(inst ltStr wtStr mStr)
    let((cdf)
      cdf = cdfGetInstCDF(inst)
      when(cdf
        cdfgData = cdf
        cdf~>lt~>value = ltStr cdf~>wt~>value = wtStr cdf~>mimflag~>value = "3" cdf~>total_m~>value = mStr cdf~>m~>value = mStr
        errset(_mimcap_9m_2p0_CB('lt) nil)
        errset(_mimcap_9m_2p0_CB('wt) nil)
        errset(_mimcap_9m_2p0_CB('mimflag) nil)
        errset(_mimcap_9m_2p0_CB('total_m) nil)
      )
    )
  )

  procedure(v3SymPin(sym name dir pt1 pt2 lblPt)
    let((net term rect)
      dbCreateLine(sym '("pin" "drawing") list(pt1 pt2))
      rect = dbCreateRect(sym '("pin" "drawing") list(list(car(pt1)-0.025 cadr(pt1)-0.025) list(car(pt1)+0.025 cadr(pt1)+0.025)))
      net  = dbMakeNet(sym name)
      term = dbCreateTerm(net name dir)
      dbCreatePin(net rect)
      dbCreateLabel(sym '("pin" "label") lblPt name "centerCenter" "R0" "stick" 0.05)
    )
  )

  ; ==========================================================================
  ; 1. BUILD cmfb_ota_1stg (schematic + symbol)
  ; ==========================================================================
  let((cv sym mN mP mR mC
       nVdd nGnd nIbias nVsense nVref nVcmfb nVtail nVd1 nVd1m nVcm
       iMb iMtail iM1 iM2 iR1a iR1b iR2a iR2b iCc)

    cv = dbOpenCellViewByType(libName "cmfb_ota_1stg" "schematic" "schematic" "w")
    mN = dbOpenCellViewByType("tsmcN65" "nch_25od33" "symbol" nil "r")
    mR = dbOpenCellViewByType("tsmcN65" "rppolywo"   "symbol" nil "r")
    mC = dbOpenCellViewByType("tsmcN65" "mimcap"     "symbol" nil "r")

    nVdd    = v3PlacePin(cv "vdd"       "inputOutput" '(0.0 5.0)    "R0")
    nGnd    = v3PlacePin(cv "gnd"       "inputOutput" '(0.0 0.0)    "R0")
    nIbias  = v3PlacePin(cv "ibias_cm"  "input"       '(-0.5 1.5)   "R0")
    nVsense = v3PlacePin(cv "vcm_sense" "input"       '(1.75 2.5)   "R0")
    nVref   = v3PlacePin(cv "vcm_ref"   "input"       '(6.25 2.5)   "R180")
    nVcmfb  = v3PlacePin(cv "vcmfb"     "output"      '(7.5 3.125)  "R0")

    nVtail = dbMakeNet(cv "vtail_c")
    nVd1   = dbMakeNet(cv "vd1")
    nVd1m  = dbMakeNet(cv "vd1_m")
    nVcm   = dbMakeNet(cv "vc_m")

    ; Rails
    v3AddSegH(cv nVdd '(0.0 2.75 5.25 6.75) 5.0)
    v3AddLabel(cv nVdd '(4.0 5.0) "vdd")
    v3AddSegH(cv nGnd '(0.0 0.5 0.75 4.0 4.25) 0.0)
    v3AddLabel(cv nGnd '(2.0 0.0) "gnd")

    ; Bias Diode Mb_cm (1u/1.5u) at (0.25 1.0): G=(0.25 1.0), D=(0.5 1.1875), B=(0.5 1.0), S=(0.5 0.8125)
    iMb = dbCreateInst(cv mN "Mb_cm" '(0.25 1.0) "R0" 1)
    v3SetMos(iMb "1u" "1" "1.5u")
    v3Conn(cv iMb '(("D" "ibias_cm") ("G" "ibias_cm") ("S" "gnd") ("B" "gnd")))
    v3AddWire(cv nGnd   '((0.5 0.8125) (0.5 0.0)))
    v3AddWire(cv nGnd   '((0.5 1.0) (0.75 1.0) (0.75 0.0)))
    v3AddWire(cv nIbias '((-0.5 1.5) (0.0 1.5)))
    v3AddWire(cv nIbias '((0.0 1.5) (0.5 1.5)))
    v3AddWire(cv nIbias '((0.0 1.5) (0.0 1.0) (0.25 1.0)))
    v3AddWire(cv nIbias '((0.5 1.5) (0.5 1.1875)))
    v3AddWire(cv nIbias '((0.5 1.5) (3.5 1.5) (3.5 1.0) (3.75 1.0)))
    v3AddLabel(cv nIbias '(2.0 1.5) "ibias_cm")

    ; Tail Mtail_c (1u/1.5u) at (3.75 1.0): G=(3.75 1.0), D=(4.0 1.1875), B=(4.0 1.0), S=(4.0 0.8125)
    iMtail = dbCreateInst(cv mN "Mtail_c" '(3.75 1.0) "R0" 1)
    v3SetMos(iMtail "1u" "1" "1.5u")
    v3Conn(cv iMtail '(("D" "vtail_c") ("G" "ibias_cm") ("S" "gnd") ("B" "gnd")))
    v3AddWire(cv nGnd   '((4.0 0.8125) (4.0 0.0)))
    v3AddWire(cv nGnd   '((4.0 1.0) (4.25 1.0) (4.25 0.0)))
    v3AddWire(cv nVtail '((4.0 1.1875) (4.0 2.0)))
    v3AddWire(cv nVtail '((4.0 2.0) (2.75 2.0) (2.75 2.3125)))
    v3AddWire(cv nVtail '((4.0 2.0) (5.25 2.0) (5.25 2.3125)))
    v3AddLabel(cv nVtail '(4.0 2.0) "vtail_c")

    ; Diff Pair Mcm1 (0.8u/2.0u) & Mcm2 (0.8u/2.0u)
    iM1 = dbCreateInst(cv mN "Mcm1" '(2.5 2.5) "R0" 1)
    v3SetMos(iM1 "800n" "1" "2u")
    v3Conn(cv iM1 '(("D" "vd1") ("G" "vcm_sense") ("S" "vtail_c") ("B" "gnd")))
    v3AddWire(cv nVsense '((1.75 2.5) (2.5 2.5)))
    v3AddWire(cv nGnd    '((2.75 2.5) (3.125 2.5)))
    v3AddLabel(cv nGnd '(3.0 2.5) "gnd")

    iM2 = dbCreateInst(cv mN "Mcm2" '(5.5 2.5) "MY" 1)
    v3SetMos(iM2 "800n" "1" "2u")
    v3Conn(cv iM2 '(("D" "vcmfb") ("G" "vcm_ref") ("S" "vtail_c") ("B" "gnd")))
    v3AddWire(cv nVref '((5.5 2.5) (6.25 2.5)))
    v3AddWire(cv nGnd  '((5.25 2.5) (4.875 2.5)))
    v3AddLabel(cv nGnd '(5.0 2.5) "gnd")

    ; Series load resistors Left: Rload1a + Rload1b (each w=1u, l=265u ~ 213k -> 425k total)
    iR1a = dbCreateInst(cv mR "Rload1a" '(2.75 4.75) "R0" 1)
    v3SetRes(iR1a "1u" "265u")
    v3Conn(cv iR1a '(("PLUS" "vdd") ("MINUS" "vd1_m")))
    v3AddWire(cv nVdd '((2.75 5.0) (2.75 4.75)))

    iR1b = dbCreateInst(cv mR "Rload1b" '(2.75 4.0) "R0" 1)
    v3SetRes(iR1b "1u" "265u")
    v3Conn(cv iR1b '(("PLUS" "vd1_m") ("MINUS" "vd1")))
    v3AddWire(cv nVd1m '((2.75 4.375) (2.75 4.0)))
    v3AddWire(cv nVd1  '((2.75 3.625) (2.75 2.6875)))

    ; Series load resistors Right: Rload2a + Rload2b (each w=1u, l=265u ~ 213k -> 425k total)
    iR2a = dbCreateInst(cv mR "Rload2a" '(5.25 4.75) "R0" 1)
    v3SetRes(iR2a "1u" "265u")
    v3Conn(cv iR2a '(("PLUS" "vdd") ("MINUS" "vc_m")))
    v3AddWire(cv nVdd '((5.25 5.0) (5.25 4.75)))

    iR2b = dbCreateInst(cv mR "Rload2b" '(5.25 4.0) "R0" 1)
    v3SetRes(iR2b "1u" "265u")
    v3Conn(cv iR2b '(("PLUS" "vc_m") ("MINUS" "vcmfb")))
    v3AddWire(cv nVcm '((5.25 4.375) (5.25 4.0)))

    ; Output node vcmfb with explicit T-junction at (5.25 3.125) and (6.75 3.125)
    v3AddWire(cv nVcmfb '((5.25 3.625) (5.25 3.125)))
    v3AddWire(cv nVcmfb '((5.25 3.125) (5.25 2.6875)))
    v3AddWire(cv nVcmfb '((5.25 3.125) (6.75 3.125)))
    v3AddWire(cv nVcmfb '((6.75 3.125) (7.5 3.125)))

    ; Dominant-pole compensation cap Ccmfb (50u x 50u, mf=3 -> 15.2 pF) from vdd to vcmfb
    iCc = dbCreateInst(cv mC "Ccmfb" '(6.75 4.25) "R0" 1)
    v3SetCap(iCc "50u" "50u" "3")
    v3Conn(cv iCc '(("PLUS" "vdd") ("MINUS" "vcmfb")))
    v3AddWire(cv nVdd   '((6.75 5.0) (6.75 4.25)))
    v3AddWire(cv nVcmfb '((6.75 3.875) (6.75 3.125)))

    dbClose(mN) dbClose(mR) dbClose(mC)
    dbSave(cv) dbClose(cv)
    printf("SAVED_SCHEMATIC %s/cmfb_ota_1stg\n" libName)

    ; Symbol for cmfb_ota_1stg
    sym = dbOpenCellViewByType(libName "cmfb_ota_1stg" "symbol" "schematicSymbol" "w")
    dbCreatePolygon(sym '("device" "drawing") '((0.0 0.5) (1.0 0.0) (0.0 -0.5)))
    dbCreateRect(sym '("instance" "drawing") '((-0.25 -0.75) (1.25 0.75)))
    dbCreateLabel(sym '("annotate" "drawing7") '(0.5 0.625) "cdsName()" "centerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(sym '("device" "label") '(0.38 0.0) "CMFB" "centerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(sym '("device" "label") '(0.12 0.25) "+" "centerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(sym '("device" "label") '(0.12 -0.25) "-" "centerCenter" "R0" "stick" 0.0625)
    v3SymPin(sym "vcm_sense" "input"       '(-0.25 0.25)  '(0.0 0.25)    '(-0.18 0.35))
    v3SymPin(sym "vcm_ref"   "input"       '(-0.25 -0.25) '(0.0 -0.25)   '(-0.18 -0.35))
    v3SymPin(sym "vcmfb"     "output"      '(1.25 0.0)    '(1.0 0.0)     '(1.18 0.12))
    v3SymPin(sym "vdd"       "inputOutput" '(0.375 0.625) '(0.375 0.3125) '(0.55 0.58))
    v3SymPin(sym "gnd"       "inputOutput" '(0.375 -0.625) '(0.375 -0.3125) '(0.55 -0.58))
    v3SymPin(sym "ibias_cm"  "input"       '(0.0 -0.625)  '(0.0 -0.5)    '(-0.22 -0.58))
    dbSave(sym) dbClose(sym)
    printf("SAVED_SYMBOL %s/cmfb_ota_1stg\n" libName)
  )

  ; ==========================================================================
  ; 2. BUILD ota_2stg_full (Hierarchical: ota_2stg_diff + cmfb_ota_1stg + Rcms/Ccms)
  ; ==========================================================================
  let((cv sym mOta mCmfb mR mC
       nVdd nGnd nInp nInn nOutp nOutn nVcmref nIbOta nIbCm nVsense nVcmfb
       iOta iCmfb iRp iRn iCp iCn)

    cv    = dbOpenCellViewByType(libName "ota_2stg_full" "schematic" "schematic" "w")
    mOta  = dbOpenCellViewByType(libName "ota_2stg_diff" "symbol" nil "r")
    mCmfb = dbOpenCellViewByType(libName "cmfb_ota_1stg" "symbol" nil "r")
    mR    = dbOpenCellViewByType("tsmcN65" "rppolywo"    "symbol" nil "r")
    mC    = dbOpenCellViewByType("tsmcN65" "mimcap"      "symbol" nil "r")

    nInp    = v3PlacePin(cv "inp"       "input"       '(0.0 2.25)    "R0")
    nInn    = v3PlacePin(cv "inn"       "input"       '(0.0 1.75)    "R0")
    nOutp   = v3PlacePin(cv "outp"      "output"      '(5.5 2.25)    "R0")
    nOutn   = v3PlacePin(cv "outn"      "output"      '(5.5 1.75)    "R0")
    nVdd    = v3PlacePin(cv "vdd"       "inputOutput" '(0.0 3.5)     "R0")
    nGnd    = v3PlacePin(cv "gnd"       "inputOutput" '(0.0 -1.5)    "R0")
    nIbOta  = v3PlacePin(cv "ibias_ota" "input"       '(0.0 0.75)    "R0")
    nIbCm   = v3PlacePin(cv "ibias_cm"  "input"       '(0.0 -0.75)   "R0")
    nVcmref = v3PlacePin(cv "vcm_ref"   "input"       '(0.0 -0.25)   "R0")

    nVsense = dbMakeNet(cv "vcm_sense")
    nVcmfb  = dbMakeNet(cv "vcmfb")

    ; Instantiate ota_2stg_diff at (1.5 2.0):
    ;   inp=(1.25 2.25) inn=(1.25 1.75) outp=(3.0 2.25) outn=(3.0 1.75)
    ;   vdd=(1.875 2.875) gnd=(1.875 1.125) vcmfb=(2.25 1.125) ibias=(1.5 1.125)
    iOta = dbCreateInst(cv mOta "I_OTA" '(1.5 2.0) "R0" 1)
    v3Conn(cv iOta '(("inp" "inp") ("inn" "inn") ("outp" "outp") ("outn" "outn")
                     ("vdd" "vdd") ("gnd" "gnd") ("vcmfb" "vcmfb") ("ibias" "ibias_ota")))
    v3AddWire(cv nInp   '((0.0 2.25) (1.25 2.25)))
    v3AddWire(cv nInn   '((0.0 1.75) (1.25 1.75)))
    v3AddWire(cv nVdd   '((0.0 3.5) (1.875 3.5) (1.875 2.875)))
    v3AddLabel(cv nVdd '(1.0 3.5) "vdd")
    v3AddWire(cv nIbOta '((0.0 0.75) (1.5 0.75) (1.5 1.125)))
    v3AddWire(cv nGnd   '((1.875 1.125) (1.875 0.75)))
    v3AddLabel(cv nGnd '(1.875 0.875) "gnd")

    ; Output lines: outp splits ONLY at 3.75 & 4.75; outn splits ONLY at 4.25 & 5.25 (zero crossover solder dots!)
    v3AddSegH(cv nOutp '(3.0 3.75 4.75 5.5) 2.25)
    v3AddSegH(cv nOutn '(3.0 4.25 5.25 5.5) 1.75)

    ; CM Sense Resistors Rcms_p, Rcms_n (100k: w=1u, l=124.5u) & Caps Ccms_p, Ccms_n (200fF: 9.8u x 9.8u)
    iRp = dbCreateInst(cv mR "Rcms_p" '(3.75 1.5) "R0" 1)
    v3SetRes(iRp "1u" "124.5u")
    v3Conn(cv iRp '(("PLUS" "outp") ("MINUS" "vcm_sense")))
    v3AddWire(cv nOutp '((3.75 2.25) (3.75 1.5)))

    iRn = dbCreateInst(cv mR "Rcms_n" '(4.25 1.5) "R0" 1)
    v3SetRes(iRn "1u" "124.5u")
    v3Conn(cv iRn '(("PLUS" "outn") ("MINUS" "vcm_sense")))
    v3AddWire(cv nOutn '((4.25 1.75) (4.25 1.5)))

    iCp = dbCreateInst(cv mC "Ccms_p" '(4.75 1.5) "R0" 1)
    v3SetCap(iCp "9.8u" "9.8u" "1")
    v3Conn(cv iCp '(("PLUS" "outp") ("MINUS" "vcm_sense")))
    v3AddWire(cv nOutp '((4.75 2.25) (4.75 1.5)))

    iCn = dbCreateInst(cv mC "Ccms_n" '(5.25 1.5) "R0" 1)
    v3SetCap(iCn "9.8u" "9.8u" "1")
    v3Conn(cv iCn '(("PLUS" "outn") ("MINUS" "vcm_sense")))
    v3AddWire(cv nOutn '((5.25 1.75) (5.25 1.5)))

    ; Tie bottoms of Rcms/Ccms together -> vcm_sense -> CMFB(+)
    v3AddSegH(cv nVsense '(3.75 4.25 4.75 5.25) 1.125)
    v3AddWire(cv nVsense '((3.75 1.125) (3.75 0.25) (1.25 0.25)))
    v3AddLabel(cv nVsense '(2.5 0.25) "vcm_sense")

    ; Instantiate cmfb_ota_1stg at (1.5 0.0):
    ;   vcm_sense=(1.25 0.25) vcm_ref=(1.25 -0.25) vcmfb=(2.75 0.0)
    ;   vdd=(1.875 0.625) gnd=(1.875 -0.625) ibias_cm=(1.5 -0.625)
    iCmfb = dbCreateInst(cv mCmfb "I_CMFB" '(1.5 0.0) "R0" 1)
    v3Conn(cv iCmfb '(("vcm_sense" "vcm_sense") ("vcm_ref" "vcm_ref") ("vcmfb" "vcmfb")
                      ("vdd" "vdd") ("gnd" "gnd") ("ibias_cm" "ibias_cm")))
    v3AddWire(cv nVcmref '((0.0 -0.25) (1.25 -0.25)))
    v3AddWire(cv nIbCm   '((0.0 -0.75) (1.5 -0.75) (1.5 -0.625)))
    v3AddWire(cv nGnd    '((0.0 -1.5) (1.875 -1.5) (1.875 -0.625)))
    v3AddLabel(cv nGnd '(1.0 -1.5) "gnd")
    v3AddWire(cv nVdd    '((1.875 0.625) (2.125 0.625)))
    v3AddLabel(cv nVdd '(2.0 0.625) "vdd")
    v3AddWire(cv nVcmfb  '((2.75 0.0) (2.75 0.75) (2.25 0.75) (2.25 1.125)))
    v3AddLabel(cv nVcmfb '(2.5 0.75) "vcmfb")

    dbClose(mOta) dbClose(mCmfb) dbClose(mR) dbClose(mC)
    dbSave(cv) dbClose(cv)
    printf("SAVED_SCHEMATIC %s/ota_2stg_full\n" libName)

    ; Symbol for ota_2stg_full (drop-in VGA amplifier block!)
    sym = dbOpenCellViewByType(libName "ota_2stg_full" "symbol" "schematicSymbol" "w")
    dbCreatePolygon(sym '("device" "drawing") '((0.0 0.75) (1.25 0.0) (0.0 -0.75)))
    dbCreateRect(sym '("instance" "drawing") '((-0.25 -1.0) (1.5 1.0)))
    dbCreateLabel(sym '("annotate" "drawing7") '(0.5 0.875) "cdsName()" "centerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(sym '("device" "label") '(0.42 0.0) "OTA+CMFB" "centerCenter" "R0" "stick" 0.055)
    dbCreateLabel(sym '("device" "label") '(0.12 0.25) "+" "centerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(sym '("device" "label") '(0.12 -0.25) "-" "centerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(sym '("device" "label") '(0.80 0.20) "+" "centerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(sym '("device" "label") '(0.80 -0.20) "-" "centerCenter" "R0" "stick" 0.0625)
    v3SymPin(sym "inp"       "input"       '(-0.25 0.25)   '(0.0 0.25)    '(-0.125 0.35))
    v3SymPin(sym "inn"       "input"       '(-0.25 -0.25)  '(0.0 -0.25)   '(-0.125 -0.35))
    v3SymPin(sym "outp"      "output"      '(1.5 0.25)     '(0.833 0.25)  '(1.375 0.35))
    v3SymPin(sym "outn"      "output"      '(1.5 -0.25)    '(0.833 -0.25) '(1.375 -0.35))
    v3SymPin(sym "vdd"       "inputOutput" '(0.375 0.875)  '(0.375 0.525) '(0.55 0.82))
    v3SymPin(sym "gnd"       "inputOutput" '(0.375 -0.875) '(0.375 -0.525) '(0.55 -0.82))
    v3SymPin(sym "vcm_ref"   "input"       '(0.75 -0.875)  '(0.75 -0.30)  '(1.02 -0.78))
    v3SymPin(sym "ibias_ota" "input"       '(0.0 -0.875)   '(0.0 -0.75)   '(-0.22 -0.82))
    v3SymPin(sym "ibias_cm"  "input"       '(0.1875 -0.875) '(0.1875 -0.6375) '(0.1875 -0.96))
    dbSave(sym) dbClose(sym)
    printf("SAVED_SYMBOL %s/ota_2stg_full\n" libName)
  )
)
exit()