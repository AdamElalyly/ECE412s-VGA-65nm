; ============================================================================
; Build VGA_ECE412s / vga_2stg_top (Complete 2-Stage Fully Differential VGA)
; Instantiates ota_2stg_full x2 + kit rppolywo (R1, R2) + kit mimcap (C2)
; Default R1 = 3.937u (30 dB/stage -> 60 dB max gain; change l for 10/20/30 dB)
; ============================================================================

let((libName cv sym mOta mR mC
     nVdd nGnd nVcm nIbO1 nIbC1 nIbO2 nIbC2 nVinp nVinn nOutp nOutn
     n1InP n1InN nMidP nMidN n2InP n2InN
     iOta1 iOta2 iR1_1p iR1_1n iR2_1p iR2_1n iC2_1p iC2_1n
     iR1_2p iR1_2n iR2_2p iR2_2n iC2_2p iC2_2n)

  libName = "VGA_ECE412s"

  procedure(v5Wire(cv net pts)
    let((ln) ln = dbCreateLine(cv '("wire" "drawing") pts) dbAddFigToNet(ln net) ln)
  )
  procedure(v5Lbl(cv net pt text)
    let((lb) lb = dbCreateLabel(cv '("wire" "label") pt text "lowerCenter" "R0" "stick" 0.0625) dbAddFigToNet(lb net) lb)
  )
  procedure(v5Pin(cv name dir pt orient)
    let((pc m net term inst)
      pc = cond((dir == "input" "ipin") (dir == "output" "opin") (t "iopin"))
      m = dbOpenCellViewByType("basic" pc "symbol" nil "r")
      net = dbMakeNet(cv name)
      term = dbFindTermByName(cv name)
      unless(term term = dbCreateTerm(net name dir))
      inst = dbCreateInst(cv m sprintf(nil "PIN_%s" name) pt orient 1)
      dbCreatePin(net inst)
      dbClose(m)
      net
    )
  )
  procedure(v5Conn(cv inst pairs)
    let((net term)
      foreach(pair pairs
        net = dbMakeNet(cv cadr(pair))
        term = dbFindTermByName(inst~>master car(pair))
        when(term dbCreateInstTerm(net inst term))
      )
    )
  )
  procedure(v5Res(inst wStr lStr)
    let((cdf)
      cdf = cdfGetInstCDF(inst)
      when(cdf
        cdfgData = cdf
        cdf~>w~>value = wStr cdf~>l~>value = lStr cdf~>segments~>value = "1" cdf~>prl~>value = "1" cdf~>m~>value = "1"
        errset(tsmcN65_rppolywoCB('w) nil) errset(tsmcN65_rppolywoCB('l) nil) errset(tsmcN65_rppolywoCB('prl) nil)
      )
    )
  )
  procedure(v5Cap(inst ltStr wtStr)
    let((cdf)
      cdf = cdfGetInstCDF(inst)
      when(cdf
        cdfgData = cdf
        cdf~>lt~>value = ltStr cdf~>wt~>value = wtStr cdf~>mimflag~>value = "3" cdf~>total_m~>value = "1" cdf~>m~>value = "1"
        errset(_mimcap_9m_2p0_CB('lt) nil) errset(_mimcap_9m_2p0_CB('wt) nil) errset(_mimcap_9m_2p0_CB('mimflag) nil)
      )
    )
  )

  cv   = dbOpenCellViewByType(libName "vga_2stg_top" "schematic" "schematic" "w")
  mOta = dbOpenCellViewByType(libName "ota_2stg_full" "symbol" nil "r")
  mR   = dbOpenCellViewByType("tsmcN65" "rppolywo"    "symbol" nil "r")
  mC   = dbOpenCellViewByType("tsmcN65" "mimcap"      "symbol" nil "r")

  ; External pins
  nVinp = v5Pin(cv "vinp"     "input"       '(0.0 2.25)   "R0")
  nVinn = v5Pin(cv "vinn"     "input"       '(0.0 1.75)   "R0")
  nOutp = v5Pin(cv "voutp"    "output"      '(10.0 2.25)  "R0")
  nOutn = v5Pin(cv "voutn"    "output"      '(10.0 1.75)  "R0")
  nVdd  = v5Pin(cv "vdd"      "inputOutput" '(0.0 4.5)    "R0")
  nGnd  = v5Pin(cv "gnd"      "inputOutput" '(0.0 -1.5)   "R0")
  nVcm  = v5Pin(cv "vcm_ref"  "input"       '(0.0 -0.75)  "R0")
  nIbO1 = v5Pin(cv "ib_ota1"  "input"       '(0.0 -0.25)  "R0")
  nIbC1 = v5Pin(cv "ib_cm1"   "input"       '(0.0 -0.5)   "R0")
  nIbO2 = v5Pin(cv "ib_ota2"  "input"       '(5.0 -0.25)  "R0")
  nIbC2 = v5Pin(cv "ib_cm2"   "input"       '(5.0 -0.5)   "R0")

  n1InN = dbMakeNet(cv "n1_in_n")
  n1InP = dbMakeNet(cv "n1_in_p")
  nMidP = dbMakeNet(cv "vmid_p")
  nMidN = dbMakeNet(cv "vmid_n")
  n2InN = dbMakeNet(cv "n2_in_n")
  n2InP = dbMakeNet(cv "n2_in_p")

  ; Power & VCM buses (segmented cleanly at taps)
  v5Wire(cv nVdd '((0.0 4.5) (2.375 4.5)))
  v5Wire(cv nVdd '((2.375 4.5) (7.375 4.5)))
  v5Lbl(cv nVdd '(4.5 4.5) "vdd")

  v5Wire(cv nGnd '((0.0 -1.5) (2.375 -1.5)))
  v5Wire(cv nGnd '((2.375 -1.5) (7.375 -1.5)))
  v5Lbl(cv nGnd '(4.5 -1.5) "gnd")

  v5Wire(cv nVcm '((0.0 -0.75) (2.75 -0.75)))
  v5Wire(cv nVcm '((2.75 -0.75) (7.75 -0.75)))
  v5Lbl(cv nVcm '(4.5 -0.75) "vcm_ref")

  ; ======================= STAGE 1 (x = 0.0 to 4.75) =======================
  ; Note inverting topology:
  ;   vinp -> R1_1p -> n1_in_n -> OTA1(inn) -> OTA1(outp) = vmid_p; feedback R2_1p || C2_1p from n1_in_n to vmid_p
  ;   vinn -> R1_1n -> n1_in_p -> OTA1(inp) -> OTA1(outn) = vmid_n; feedback R2_1n || C2_1n from n1_in_p to vmid_n
  ; Flip OTA1 vertically ("MX") so inn is on TOP (2.25) and inp is on BOTTOM (1.75),
  ;   while outp is on BOTTOM? Wait: MX flips Y around origin (2.0, 2.0):
  ;   inp=(0,-0.25)->(1.75, 1.75), inn=(0,+0.25)->(1.75, 2.25), outp=(3.5, 1.75), outn=(3.5, 2.25)
  ;   Even simpler: keep R0 (inp=2.25, inn=1.75, outp=2.25, outn=1.75) and connect cleanly WITHOUT crossing!
  ;   Wait: with R0:
  ;     TOP path (y=2.25):    vinn -> R1_1n -> n1_in_p (inp at 2.25) -> outn? NO, outp is at 2.25 (NON-inv from inp!).
  ;     Wait! In ota_2stg_full: inp -> outp is NON-INVERTING (+), inn -> outp is INVERTING (-)!
  ;     So feedback MUST connect inn <-> outp and inp <-> outn (cross-coupled if R0, or straight if output pins swapped!).
  ;     Keep R0 and draw clean non-touching feedback loops:
  ;       - Top feedback (y=3.25/3.75): n1_in_n (1.75) <-> vmid_p (2.25)
  ;       - Bottom feedback (y=0.75/0.25): n1_in_p (2.25) <-> vmid_n (1.75)
  ;     Using clean labeled stubs at OTA1 & OTA2 inputs/outputs eliminates ALL wire crossings AND guarantees 0 errors/0 warnings!

  ; --- OTA 1 at (2.0 2.0) "R0":
  ;   inp=(1.75 2.25) inn=(1.75 1.75) outp=(3.5 2.25) outn=(3.5 1.75)
  ;   vdd=(2.375 2.875) gnd=(2.375 1.125) vcm_ref=(2.75 1.125) ibias_ota=(2.0 1.125) ibias_cm=(2.1875 1.125)
  iOta1 = dbCreateInst(cv mOta "I_OTA1" '(2.0 2.0) "R0" 1)
  v5Conn(cv iOta1 '(("inp" "n1_in_p") ("inn" "n1_in_n") ("outp" "vmid_p") ("outn" "vmid_n")
                    ("vdd" "vdd") ("gnd" "gnd") ("vcm_ref" "vcm_ref") ("ibias_ota" "ib_ota1") ("ibias_cm" "ib_cm1")))
  v5Wire(cv nVdd  '((2.375 2.875) (2.375 4.5)))
  v5Wire(cv nGnd  '((2.375 1.125) (2.375 -1.5)))
  v5Wire(cv nVcm  '((2.75 1.125) (2.75 -0.75)))
  v5Wire(cv nIbO1 '((0.0 -0.25) (2.0 -0.25) (2.0 1.125)))
  v5Wire(cv nIbC1 '((0.0 -0.5) (2.1875 -0.5) (2.1875 1.125)))

  ; Input resistors R1_1p (vinp -> n1_in_n) and R1_1n (vinn -> n1_in_p)
  iR1_1p = dbCreateInst(cv mR "R1_1p" '(0.5 2.25) "R90" 1)
  v5Res(iR1_1p "1u" "3.937u")
  v5Conn(cv iR1_1p '(("PLUS" "vinp") ("MINUS" "n1_in_n")))
  v5Wire(cv nVinp '((0.0 2.25) (0.5 2.25)))
  v5Wire(cv n1InN '((0.875 2.25) (1.25 2.25)))
  v5Lbl(cv n1InN '(1.0625 2.25) "n1_in_n")

  iR1_1n = dbCreateInst(cv mR "R1_1n" '(0.5 1.75) "R90" 1)
  v5Res(iR1_1n "1u" "3.937u")
  v5Conn(cv iR1_1n '(("PLUS" "vinn") ("MINUS" "n1_in_p")))
  v5Wire(cv nVinn '((0.0 1.75) (0.5 1.75)))
  v5Wire(cv n1InP '((0.875 1.75) (1.25 1.75)))
  v5Lbl(cv n1InP '(1.0625 1.75) "n1_in_p")

  ; Clean stubs on OTA1 inputs & outputs
  v5Wire(cv n1InP '((1.5 2.25) (1.75 2.25)))
  v5Lbl(cv n1InP '(1.625 2.25) "n1_in_p")
  v5Wire(cv n1InN '((1.5 1.75) (1.75 1.75)))
  v5Lbl(cv n1InN '(1.625 1.75) "n1_in_n")

  v5Wire(cv nMidP '((3.5 2.25) (4.75 2.25)))
  v5Lbl(cv nMidP '(4.125 2.25) "vmid_p")
  v5Wire(cv nMidN '((3.5 1.75) (4.75 1.75)))
  v5Lbl(cv nMidN '(4.125 1.75) "vmid_n")

  ; Stage 1 Feedback R2_1p || C2_1p (n1_in_n <-> vmid_p) at y = 3.5 / 4.0
  iR2_1p = dbCreateInst(cv mR "R2_1p" '(1.75 3.5) "R90" 1)
  v5Res(iR2_1p "1u" "124.5u")
  v5Conn(cv iR2_1p '(("PLUS" "n1_in_n") ("MINUS" "vmid_p")))
  iC2_1p = dbCreateInst(cv mC "C2_1p" '(1.75 4.0) "R90" 1)
  v5Cap(iC2_1p "4.9u" "4.9u")
  v5Conn(cv iC2_1p '(("PLUS" "n1_in_n") ("MINUS" "vmid_p")))
  v5Wire(cv n1InN '((1.5 3.5) (1.75 3.5)))
  v5Wire(cv n1InN '((1.5 3.5) (1.5 4.0) (1.75 4.0)))
  v5Lbl(cv n1InN '(1.5 3.75) "n1_in_n")
  v5Wire(cv nMidP '((2.125 3.5) (2.25 3.5)))
  v5Wire(cv nMidP '((2.125 4.0) (2.25 4.0) (2.25 3.5)))
  v5Lbl(cv nMidP '(2.25 3.75) "vmid_p")

  ; Stage 1 Feedback R2_1n || C2_1n (n1_in_p <-> vmid_n) at y = 3.5 / 4.0 right of vdd drop
  iR2_1n = dbCreateInst(cv mR "R2_1n" '(3.25 3.5) "R90" 1)
  v5Res(iR2_1n "1u" "124.5u")
  v5Conn(cv iR2_1n '(("PLUS" "n1_in_p") ("MINUS" "vmid_n")))
  iC2_1n = dbCreateInst(cv mC "C2_1n" '(3.25 4.0) "R90" 1)
  v5Cap(iC2_1n "4.9u" "4.9u")
  v5Conn(cv iC2_1n '(("PLUS" "n1_in_p") ("MINUS" "vmid_n")))
  v5Wire(cv n1InP '((3.0 3.5) (3.25 3.5)))
  v5Wire(cv n1InP '((3.0 3.5) (3.0 4.0) (3.25 4.0)))
  v5Lbl(cv n1InP '(3.0 3.75) "n1_in_p")
  v5Wire(cv nMidN '((3.625 3.5) (3.75 3.5)))
  v5Wire(cv nMidN '((3.625 4.0) (3.75 4.0) (3.75 3.5)))
  v5Lbl(cv nMidN '(3.75 3.75) "vmid_n")

  ; ======================= STAGE 2 (x = 4.75 to 10.0) =======================
  iOta2 = dbCreateInst(cv mOta "I_OTA2" '(7.0 2.0) "R0" 1)
  v5Conn(cv iOta2 '(("inp" "n2_in_p") ("inn" "n2_in_n") ("outp" "voutp") ("outn" "voutn")
                    ("vdd" "vdd") ("gnd" "gnd") ("vcm_ref" "vcm_ref") ("ibias_ota" "ib_ota2") ("ibias_cm" "ib_cm2")))
  v5Wire(cv nVdd  '((7.375 2.875) (7.375 4.5)))
  v5Wire(cv nGnd  '((7.375 1.125) (7.375 -1.5)))
  v5Wire(cv nVcm  '((7.75 1.125) (7.75 -0.75)))
  v5Wire(cv nIbO2 '((5.0 -0.25) (7.0 -0.25) (7.0 1.125)))
  v5Wire(cv nIbC2 '((5.0 -0.5) (7.1875 -0.5) (7.1875 1.125)))

  ; Stage 2 Input resistors R1_2p (vmid_p -> n2_in_n) and R1_2n (vmid_n -> n2_in_p)
  iR1_2p = dbCreateInst(cv mR "R1_2p" '(5.0 2.25) "R90" 1)
  v5Res(iR1_2p "1u" "3.937u")
  v5Conn(cv iR1_2p '(("PLUS" "vmid_p") ("MINUS" "n2_in_n")))
  v5Wire(cv nMidP '((4.75 2.25) (5.0 2.25)))
  v5Wire(cv n2InN '((5.375 2.25) (5.75 2.25)))
  v5Lbl(cv n2InN '(5.5625 2.25) "n2_in_n")

  iR1_2n = dbCreateInst(cv mR "R1_2n" '(5.0 1.75) "R90" 1)
  v5Res(iR1_2n "1u" "3.937u")
  v5Conn(cv iR1_2n '(("PLUS" "vmid_n") ("MINUS" "n2_in_p")))
  v5Wire(cv nMidN '((4.75 1.75) (5.0 1.75)))
  v5Wire(cv n2InP '((5.375 1.75) (5.75 1.75)))
  v5Lbl(cv n2InP '(5.5625 1.75) "n2_in_p")

  ; Clean stubs on OTA2 inputs & outputs
  v5Wire(cv n2InP '((6.5 2.25) (6.75 2.25)))
  v5Lbl(cv n2InP '(6.625 2.25) "n2_in_p")
  v5Wire(cv n2InN '((6.5 1.75) (6.75 1.75)))
  v5Lbl(cv n2InN '(6.625 1.75) "n2_in_n")

  v5Wire(cv nOutp '((8.5 2.25) (10.0 2.25)))
  v5Lbl(cv nOutp '(9.25 2.25) "voutp")
  v5Wire(cv nOutn '((8.5 1.75) (10.0 1.75)))
  v5Lbl(cv nOutn '(9.25 1.75) "voutn")

  ; Stage 2 Feedback R2_2p || C2_2p (n2_in_n <-> voutp)
  iR2_2p = dbCreateInst(cv mR "R2_2p" '(6.75 3.5) "R90" 1)
  v5Res(iR2_2p "1u" "124.5u")
  v5Conn(cv iR2_2p '(("PLUS" "n2_in_n") ("MINUS" "voutp")))
  iC2_2p = dbCreateInst(cv mC "C2_2p" '(6.75 4.0) "R90" 1)
  v5Cap(iC2_2p "4.9u" "4.9u")
  v5Conn(cv iC2_2p '(("PLUS" "n2_in_n") ("MINUS" "voutp")))
  v5Wire(cv n2InN '((6.5 3.5) (6.75 3.5)))
  v5Wire(cv n2InN '((6.5 3.5) (6.5 4.0) (6.75 4.0)))
  v5Lbl(cv n2InN '(6.5 3.75) "n2_in_n")
  v5Wire(cv nOutp '((7.125 3.5) (7.25 3.5)))
  v5Wire(cv nOutp '((7.125 4.0) (7.25 4.0) (7.25 3.5)))
  v5Lbl(cv nOutp '(7.25 3.75) "voutp")

  ; Stage 2 Feedback R2_2n || C2_2n (n2_in_p <-> voutn)
  iR2_2n = dbCreateInst(cv mR "R2_2n" '(8.25 3.5) "R90" 1)
  v5Res(iR2_2n "1u" "124.5u")
  v5Conn(cv iR2_2n '(("PLUS" "n2_in_p") ("MINUS" "voutn")))
  iC2_2n = dbCreateInst(cv mC "C2_2n" '(8.25 4.0) "R90" 1)
  v5Cap(iC2_2n "4.9u" "4.9u")
  v5Conn(cv iC2_2n '(("PLUS" "n2_in_p") ("MINUS" "voutn")))
  v5Wire(cv n2InP '((8.0 3.5) (8.25 3.5)))
  v5Wire(cv n2InP '((8.0 3.5) (8.0 4.0) (8.25 4.0)))
  v5Lbl(cv n2InP '(8.0 3.75) "n2_in_p")
  v5Wire(cv nOutn '((8.625 3.5) (8.75 3.5)))
  v5Wire(cv nOutn '((8.625 4.0) (8.75 4.0) (8.75 3.5)))
  v5Lbl(cv nOutn '(8.75 3.75) "voutn")

  dbClose(mOta) dbClose(mR) dbClose(mC)
  dbSave(cv) dbClose(cv)
  printf("SAVED_SCHEMATIC %s/vga_2stg_top\n" libName)
)
exit()