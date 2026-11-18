IBACCRPT ;EDE/JWS - RPC FOR IENS, ENCOUNTER DATA, and WRITEBACK FOR TAS ACC CLAIMS RECONCILIATION REPORT; Jun 06, 2023
 ;;2.0;INTEGRATED BILLING;**770,855**;21-MAR-94;Build 8
 ;;Per VA Directive 6402, this routine should not be modified.
 ;
 ; Reference to ENCODE^XLFJSON in ICR #6682
 Q
 ;
GET(RESULT,ARG) ;RPC ; ACC Reconciliation - get list of encounter iens to extract
 ;
 N IBIEN,CT,STOP,IBSTT,IBSAVE,STOPCT,CUTOFF   ;WCJ;EBILL-5901
 K RESULT
 ;
 ;only want to send the claim "after hours" except for initial ingestion
 S CUTOFF=$$FIND1^DIC(364.991,,"X","ACC_CRR_AFTERHOURS")   ;WCJ;EBILL-5901
 S CUTOFF=$S(CUTOFF:$$GET1^DIQ(364.991,CUTOFF_",",.1),1:1800)   ;WCJ;EBILL-5901
 I $E($P($$NOW^XLFDT,".",2)_"0000",1,4)>CUTOFF K CUTOFF  ;WCJ;EBILL-5901   CUTOFF will not be defined after this line if we are already past it
 ;
 D DTNOLF^DICRW
 ; STOPCT is ienLimit if needed
 S STOPCT=+$G(ARG("IENLIMIT"))
 ;set IBSTT = time stamp to check, needs to complete in < 30 seconds due to TAS-API express timeout
 S IBSTT=$P($H,",",2)
 S IBSAVE("site")=$P($$SITE^VASITE(),"^",3)
 ; "E" index in file 364.9 contains X12 file entries that are flagged READY FOR POWER BI EXTRACT, field .21 - this field is reset in WriteBack
 S IBIEN="A",(CT,STOP)=0 F  S IBIEN=$O(^IBA(364.9,"E",1,IBIEN),-1) Q:IBIEN=""  D  Q:STOP  I STOPCT,CT>(STOPCT-1) Q    ;IB855;EBILL-5901;going backwards
 . I $G(CUTOFF),$P($G(^IBA(364.9,IBIEN,0)),U,32)]""  Q  ;WCJ;IB*2.0*855  only stop records if it was already sent one (not initial ingest), and we are not AFTER HOURS
 . S CT=$G(CT)+1
 . S IBSAVE("ACCiens",CT,"ien")=IBIEN
 . I ($P($H,",",2)-IBSTT)>25 S STOP=1
 . Q
 D ENCODE^XLFJSON("IBSAVE","RESULT")   ;ICR #6682 (Supported)
 D FINISH
 Q
 ;
FINISH ; enclose message in '[ ]' when a Bundle
 N X
 I $G(RESULT(1))=""!($G(RESULT(1))="{}") S RESULT(1)="[{}]" Q
 S RESULT(1)="["_RESULT(1)
 S X=$O(RESULT("A"),-1)
 S RESULT(X)=RESULT(X)_"]"
 Q
 ;
GET1(RESULT,ARG) ;get claim data for ACC Power BI report
 ;
 N IBSAVE,IBDATA,X,IBDATA2,CURRBILLSEQ,TOTCHG,OFFSTAMT,ACCHISTORY,HISTARRAY,INITERRORS,ERRARRAY,PRIMINSIEN
 N SECINS,IB399,IBSDST,IBSDEND,LASTONE,CANCELLED
 ;
 K RESULT
 D DTNOLF^DICRW
 ;
 ; Get IEN for ACC X12 CLAIMS file 364.9
 S IBIEN=$G(ARG("IEN364.9"))
 I IBIEN="" S IBIEN=$G(ARG("IEN3649"))
 I IBIEN="" D FINISH Q
 I '$D(^IBA(364.9,IBIEN,0)) D FINISH Q
 ;
 ; Collect Information
 S IBDATA=$G(^IBA(364.9,IBIEN,0)),IBDATA2=$G(^(2))
 S X=$$GET1^DIQ(364.9,IBIEN_",",.01,"I")
 I X'="" S IBSAVE("DateReceived")=$S($E(X)=3:20,1:19)_$E(X,2,3)_"-"_$E(X,4,5)_"-"_$E(X,6,7)
 S IBSAVE("Site")=$P($$SITE^VASITE(),"^",3)
 S IBSAVE("Division")=$P(IBDATA,"^",20)
 S IBSAVE("VistaClaim")=$$GET1^DIQ(364.9,IBIEN_",",2.02)
 S IBSAVE("PayerEDIclaimNum")=$P(IBDATA,"^",15)
 S IBSAVE("TCNRefF8")=$P(IBDATA,"^",29)  ;WCJ;EBIL-5901; REF*F8
 S IBSAVE("FormType")=$P(IBDATA,"^",5)_"-"_$S($P(IBDATA,"^",6)=2:"P",$P(IBDATA,"^",6)=3:"I",$P(IBDATA,"^",6)=7:"D",1:"")
 S IBSAVE("WorklistGroup")=$$GET1^DIQ(364.9,IBIEN_",",3.02,"I")
 S IBSAVE("CCPaidAmt")=$$GET1^DIQ(364.9,IBIEN_",",.27) ;Is this the same as ReimbursedAmount?
 ;
 ;WCJ;EBIL-5901;get Service Date Range (from X12 if need be)
 D SDR(IBIEN,IBDATA,.IBSDST,.IBSDEND)
 I $G(IBSDST)]"" S IBSAVE("DateOfServiceStart")=IBSDST
 I $G(IBSDEND) S IBSAVE("DateOfServiceEnd")=IBSDEND
 ;
 S IB399=+$P(IBDATA2,U,2)  ;WCJ;EBILL-5901; get the internal claim number created by ACC claims
 S LASTONE=$$LASTONE(IB399)   ;  follow it until it's logical conclusion
 S IB399=$P(LASTONE,U,2)_","   ; get the claim number and add a comma (not sure that is needed anymore but the developer manual says it is
 S CANCELLED=$S(+LASTONE:0,1:1)  ; set a flag that the claim was cancelled.  I will drive some fields later on.
 ;
 ; get all fields asscoiated with a K#
 I +IB399 D
 . S X=$$CCD(IB399) I X S IBSAVE("CollectedClosedDate")=X  ;WCJ;EBILL-5901;seee if AR is COLLECTED/CLOSED
 . S IBSAVE("Insurance")=$$GET1^DIQ(399,IB399,101)  ;MJL;IB*2*855;EBILL-5901
 . S PRIMINSIEN=$$GET1^DIQ(399,IB399,101,"I")  ;MJL;IB*2*855;EBILL-5901
 . S IBSAVE("MRArequester")=$$GET1^DIQ(399,IB399,8)
 . S X=$$GET1^DIQ(399,IB399,7,"I")
 . I X'="" S IBSAVE("MRArequestDate")=$S($E(X)=3:20,1:19)_$E(X,2,3)_"-"_$E(X,4,5)_"-"_$E(X,6,7)
 . S IBSAVE("Authorized")=$$GET1^DIQ(399,IB399,11)
 . S X=$$GET1^DIQ(399,$P(IBDATA2,"^",2)_",",10,"I")
 . I X'="" S IBSAVE("AuthorizedDate")=$S($E(X)=3:20,1:19)_$E(X,2,3)_"-"_$E(X,4,5)_"-"_$E(X,6,7)
 . S IBSAVE("CollectedAmount")=$$PPA(IB399)  ; get payer paid ammount
 . ;
 . S IBSAVE("AmountBilled")=$$GET1^DIQ(399,IB399,201) ; total charges field 201 from file 399
 . I 'CANCELLED,$$MCRWNR^IBEFUNC(PRIMINSIEN) D
 .. S IBSAVE("AmountBilledMedicare")=$$GET1^DIQ(399,IB399,201) ; total charges field 201 from file 399;WCJ;EBILL-5901
 .. S X=$$MAA(IB399)
 .. I X'="" S IBSAVE("MedicareAllowedAmount")=X
 . ;
 . I 'CANCELLED,'$$MCRWNR^IBEFUNC(PRIMINSIEN) S IBSAVE("AmountBilledCommercial")=$$GET1^DIQ(399,IB399,201) ; total charges field 201 from file 399;WCJ;EBILL-5901
 . ;
 . S IBSAVE("SecondaryInsurance")=$$GET1^DIQ(399,IB399,102)
 . S SECINS=$$GET1^DIQ(399,IB399,102,"I")
 . ;
 . ;Only print Secondary Amount Billed if Current Bill Payer Sequence (.21) is Secondary and not Medicare
 . S CURRBILLSEQ=$$GET1^DIQ(399,$P(IBDATA2,"^",2)_",",.21)
 . I 'CANCELLED,$E(CURRBILLSEQ)="S",'$$MCRWNR^IBEFUNC(SECINS) D 
 .. S TOTCHG=$$GET1^DIQ(399,$P(IBDATA2,"^",2)_",",201)
 .. S OFFSTAMT=$$GET1^DIQ(399,$P(IBDATA2,"^",2)_",",202)
 .. S IBSAVE("SecondaryAmtBilled")=TOTCHG-OFFSTAMT
 ;
 I '+IB399 D
 . S IBSAVE("Insurance")=$$GET1^DIQ(364.9,IBIEN_",",.17)  ;MJL;IB*2*855;EBILL-5901
 . S PRIMINSIEN=$$GET1^DIQ(364.9,IBIEN_",",.17,"I")  ;MJL;IB*2*855;EBILL-5901
 ;
 ;Get Previous Activity History Array and make it JSON ready
 D GETS^DIQ(364.9,IBIEN_",","4*","IE","ACCHISTORY","ERROR")
 D REORDER(.ACCHISTORY)
 D PARSEHISTORY(.ACCHISTORY,.HISTARRAY)
 M IBSAVE("History")=HISTARRAY
 ;
 ;Get Initial Errors Array and make it JSON ready
 D GETS^DIQ(364.9,IBIEN_",","7*","","INITERRORS","ERROR")
 D PARSEERRORS(.INITERRORS,.ERRARRAY)
 M IBSAVE("InitialErrorCodes")=ERRARRAY
 ;
 D ENCODE^XLFJSON("IBSAVE","RESULT")   ;ICR #6682 (Supported)
 D FINISH
 Q
 ;
PARSEERRORS(INITERRORS,ERRARRAY)  ;Parse out the Initial Errors to prepare for JSON
 N NODE1,NODE2,NODE3,COUNTER
 I '$D(INITERRORS) Q ""
 S COUNTER=0
 S NODE1=""
 F  S NODE1=$O(INITERRORS(NODE1)) Q:'NODE1  D
 .S NODE2=""
 .F  S NODE2=$O(INITERRORS(NODE1,NODE2)) Q:'NODE2  D
 ..S NODE3=""
 ..F  S NODE3=$O(INITERRORS(NODE1,NODE2,NODE3)) Q:'NODE3  D
 ...I NODE3=".01" D
 ....S COUNTER=COUNTER+1
 ....S ERRARRAY(COUNTER,"errorCode")=$G(INITERRORS(NODE1,NODE2,NODE3))
 Q
 ;
 ; need sorted in order, not collating sequence
 ; was 1,10,11,...2,3,4,5,6,7,8,9
REORDER(ACCHISTORY) ;
 N REVISED
 N NODE1,NODE2
 S NODE1=""
 F  S NODE1=$O(ACCHISTORY(NODE1)) Q:'NODE1  D
 . S NODE2=""
 . F  S NODE2=$O(ACCHISTORY(NODE1,NODE2)) Q:'NODE2  D
 .. M REVISED(NODE1,+NODE2)=ACCHISTORY(NODE1,NODE2)
 K ACCHISTORY
 M ACCHISTORY=REVISED
 Q
 ;
PARSEHISTORY(ACCHISTORY,HISTARRAY)  ;Parse out the Worked History to prepare for JSON
 N NODE1,NODE2,NODE3,COUNTER,X,FOUND,TMPNODE2
 I '$D(ACCHISTORY) Q ""
 S COUNTER=0
 S NODE1=""
 F  S NODE1=$O(ACCHISTORY(NODE1)) Q:'NODE1  D
 .S NODE2=""
 .F  S NODE2=$O(ACCHISTORY(NODE1,NODE2)) Q:'NODE2  D
 ..S NODE3=""
 ..F  S NODE3=$O(ACCHISTORY(NODE1,NODE2,NODE3)) Q:'NODE3  D
 ... I NODE3=".01" D  Q
 .... S COUNTER=COUNTER+1
 .... S X=$G(ACCHISTORY(NODE1,NODE2,NODE3,"I"))
 .... I X]"" S HISTARRAY(COUNTER,"Date")=$S($E(X)=3:20,1:19)_$E(X,2,3)_"-"_$E(X,4,5)_"-"_$E(X,6,7)
 ... I NODE3=".02" D  Q
 .... S HISTARRAY(COUNTER,"WorkedBy")=$G(ACCHISTORY(NODE1,NODE2,NODE3,"E"))
 ... I NODE3=".03" D  Q
 .... S HISTARRAY(COUNTER,"ActivityCode")=$G(ACCHISTORY(NODE1,NODE2,NODE3,"E"))
 ... I NODE3=".05" D  Q
 .... S HISTARRAY(COUNTER,"WorkList")=$G(ACCHISTORY(NODE1,NODE2,NODE3,"I"))
 ....; I COUNTER=1,'$O(ACCHISTORY(NODE1,NODE2)) S HISTARRAY(COUNTER,"WorkList")=$$GET1^DIQ(364.9,IBIEN_",",3.01,"I") Q  ; backup up plan - current worklist ;EBILL-7334
 .... I '$O(ACCHISTORY(NODE1,NODE2)) S HISTARRAY(COUNTER,"WorkList")=$$GET1^DIQ(364.9,IBIEN_",",3.01,"I") Q  ; backup up plan - current worklist;EBILL-7334
 ....; If first activity has no worklist, then grab initial worklist field
 .... I COUNTER=1,HISTARRAY(COUNTER,"WorkList")="" S HISTARRAY(COUNTER,"WorkList")=$$GET1^DIQ(364.9,IBIEN_",",3.02,"I") Q  ; backup up plan - inital worklist
 ....; if there is a worklist from and a worklist to and they are not the same we are good
 .... I HISTARRAY(COUNTER,"WorkList")]"",$G(ACCHISTORY(NODE1,NODE2,.04,"I"))]"",$G(ACCHISTORY(NODE1,NODE2,.04,"I"))'=$G(ACCHISTORY(NODE1,NODE2,.05,"I")) Q
 ....; If there is no worklist to but there is worklist from, that's cool as it was worked off
 ....; I HISTARRAY(COUNTER,"WorkList")="",$G(ACCHISTORY(NODE1,NODE2,.04,"I"))]"" Q  ;EBILL-7334
 ....; I '$O(ACCHISTORY(NODE1,NODE2)) D  Q   ; last activity so get the current worklist  ;EBILL-7334
 ....; . S HISTARRAY(COUNTER,"WorkList")=$$GET1^DIQ(364.9,IBIEN_",",3.01,"I")  ;EBILL-7334
 ....; dig deeper - they are the same so see who worked the next one?  (this is to overcome a bug where data in previous activity multiple not quite right.
 .... S TMPNODE2=NODE2,FOUND=0
 .... F  S TMPNODE2=$O(ACCHISTORY(NODE1,TMPNODE2)) Q:'TMPNODE2  S X=ACCHISTORY(NODE1,TMPNODE2,.04,"I") I X]"" S HISTARRAY(COUNTER,"WorkList")=X,FOUND=1 Q
 .... I FOUND Q
 .... S X=$$GET1^DIQ(364.9,IBIEN_",",3.01,"I") Q:X=""
 .... S HISTARRAY(COUNTER,"WorkList")=X
 ... I NODE3=".07" D  Q
 .... S HISTARRAY(COUNTER,"ErrorCodeStatus")=$G(ACCHISTORY(NODE1,NODE2,NODE3,"E"))
 Q
 ;
CCD(IB399) ; Collected/Closed Date - need to pop over to AR for this one
 N CCD,PRCA430
 S CCD=""
 ;
 ;get non-cancelled one
 S PRCA430=$$LASTONE(IB399)
 I 'PRCA430 Q CCD
 S PRCA430=$P(PRCA430,U,2) ; they are DINUMed
 ;
 ; see if it's "COLLECTED/CLOSED"
 I $$GET1^DIQ(430,PRCA430,8)'="COLLECTED/CLOSED" Q CCD   ; not COLLECTED/CLOSED so no COLLECTED/CLOSED DATE
 S CCD=$$GET1^DIQ(430,PRCA430,14,"I")
 Q:CCD="" CCD
 S CCD=$S($E(CCD)=3:20,1:19)_$E(CCD,2,3)_"-"_$E(CCD,4,5)_"-"_$E(CCD,6,7)
 Q CCD
 ;
 ; Service Date Range
SDR(IBIEN,IBDATA,IBSDFR,IBSDTO)  ; WCJ;EBIL-5901; get service start and end date
 N X
 I $P(IBDATA,U,33) D  Q   ; already stored the end date so just use the service start and end date
 . S X=$P(IBDATA,U,12)
 . S IBSDFR=$S($E(X)=3:20,1:19)_$E(X,2,3)_"-"_$E(X,4,5)_"-"_$E(X,6,7)
 . S X=$P(IBDATA,U,33)
 . S IBSDTO=$S($E(X)=3:20,1:19)_$E(X,2,3)_"-"_$E(X,4,5)_"-"_$E(X,6,7)
 ;
 ; figure out the start and end date from the X12 message
 N D,D1,DTOFOCC,DTOFOCCFR,DTOFOCCTO
 S D="*",D1=":"
 D PRESCAN^IBACCWLRURREV(IBIEN,,.DTOFOCCFR,.DTOFOCCTO)
 I $G(DTOFOCC)]"" D
 . S IBSDFR=$E($P(DTOFOCC,"-"),1,4)_"-"_$E($P(DTOFOCC,"-"),5,6)_"-"_$E($P(DTOFOCC,"-"),7,8)
 . S IBSDTO=$E($P(DTOFOCC,"-",2),1,4)_"-"_$E($P(DTOFOCC,"-",2),5,6)_"-"_$E($P(DTOFOCC,"-",2),7,8)
 E  D
 . S:$G(DTOFOCCFR) IBSDFR=$E(DTOFOCCFR,7,10)_"-"_$E(DTOFOCCFR,1,2)_"-"_$E(DTOFOCCFR,4,5)
 . S:$G(DTOFOCCTO) IBSDTO=$E(DTOFOCCTO,7,10)_"-"_$E(DTOFOCCTO,1,2)_"-"_$E(DTOFOCCTO,4,5)
 ;
 ; store end date so we don't have to go through this pain again.
 Q:$G(IBSDTO)=""
 N INTDT
 S INTDT=$TR(IBSDTO,"-")
 Q:$L(INTDT)'=8   ; should be CCYYMMDD at this point or bug out
 S INTDT=$S($E(INTDT,1,2)=20:3,1:2)_$E(INTDT,3,8)
 ;
 N DA,D0,DR,DIE,DIC,DI,DQ,DD,DINUM,DLAYGO,DTOUT,DUOUT
 S DA=IBIEN
 S DR=".33////"_$G(INTDT)
 S DIE="^IBA(364.9,"
 D ^DIE
 Q
 ;
MAA(IB399) ;Medicare Allowed Amount  ;MJL;IB*2*855;EBILL-5901
 ; loop thru EOB file and get MRA's associated with this claim
 ; use the function already out there to get the allowed ammounts.
 ; MRA must be processed.
 Q:'+$G(IB399)
 N SCREEN,FIELDS,FLAGS,VALUE,RETURN,ERROR,IBEOB,MAATOTAL,MAA,RTNLST
 S SCREEN="I $P(^(0),U,4)=1,$P(^(0),U,13)=1"  ;If MRA and processed
 S FIELDS="@;.01;"
 S FLAGS="X"  ;LOOK FOR EXACT MATCH
 S VALUE=$$GET1^DIQ(399,IB399,.01)
 D FIND^DIC(361.1,"",FIELDS,FLAGS,VALUE,"","",SCREEN,"","RETURN","ERROR")
 ;Loop through all entries with this claim number - add up allowed amounts
 S MAATOTAL=0,MAA=0
 S RTNLST=""
 F  S RTNLST=$O(RETURN("DILIST",2,RTNLST)) Q:'RTNLST  D
 . S IBEOB=$G(RETURN("DILIST",2,RTNLST))
 . ;Returns Total Allowed Amount by summing up all Allowed Amounts
 . S MAA=$$ALLOWED^IBCEMU2(IBEOB)
 . S MAATOTAL=MAATOTAL+MAA
 Q MAATOTAL
 ;
PPA(IB399) ;Payer Paid Amount  ;WCJ;IB*2*855;EBILL-5901
 ; loop thru EOB file and get EOB's associated with this claim
 ; EOB must be processed.
 Q:'+$G(IB399)
 N SCREEN,FIELDS,FLAGS,VALUE,RETURN,ERROR,IBEOB,PPATOTAL,PPA,RTNLST
 S SCREEN="I $P(^(0),U,4)'=1,$P(^(0),U,13)=1"  ;If NORMAL EOB and processed
 S FIELDS="@;1.01;"
 S FLAGS="X"  ;LOOK FOR EXACT MATCH
 S VALUE=$$GET1^DIQ(399,IB399,.01)
 D FIND^DIC(361.1,"",FIELDS,FLAGS,VALUE,"","",SCREEN,"","RETURN","ERROR")
 ;Loop through all entries with this claim number - add up allowed amounts
 S PPATOTAL=0,PPA=0
 S RTNLST=""
 F  S RTNLST=$O(RETURN("DILIST",2,RTNLST)) Q:'RTNLST  D
 . S PPA=$G(RETURN("DILIST","ID",RTNLST,1.01))
 . S PPATOTAL=PPATOTAL+PPA
 Q PPATOTAL
 ;
 ; Set flag for this record to be extracted.
 ; will be called from anywhere data in the report is potentially changed.
MFE(IBENC,IB399) ; Mark For Extract to SQL for powerBI reporting  ;WCJ;EBILL-5901
 ; Input:  Must send one of the following.  First one takes priority (ignores the second) if both are sent.
 ;    IBENC - IEN 364.9 - encounter number
 ;    IB399 - IEN 399 - claim number
 ;
 ; If neither sent, bug out but leave a nasty message
 I '$G(IBENC),'$G(IB399) D APPERROR^%ZTER("IBACCRPT - Seriously???") Q
 ;
 ; If encounter not sent, try to get it from the claim number.  If can't get it, bug out
 I '$G(IBENC) S IBENC=$$GETIT(IB399) Q:'$G(IBENC)  ; if an encounter doesn't have a value after function call, the claim most likely originated outside ACC 
 ;
 ; mark it for extraction
 N DA,D0,DR,DIE,DIC,DI,DQ,DD,DINUM,DLAYGO,DTOUT,DUOUT
 N X,D  ; Don't ask, FileMan changed them 
 S DA=IBENC
 S DR=".21////1"
 S DIE="^IBA(364.9,"
 D ^DIE
 Q
 ;
GETIT(IB399) ; get the encounter number from the claim number (if it can figure it out).   There may not be one if the claim did not originate in ACC. ;WCJ;EBILL-5901
 ;
 ; Input:
 ;    IB399 - IEN 399
 ;
 ; Returns
 ;    Originating encounter for this claim - IEN to 364.9
 ;
 N STOP,ENCOUNTER
 S ENCOUNTER=""
 S STOP=0
 F  D  Q:STOP
 . I $D(^IBA(364.9,"C",IB399)) S ENCOUNTER=$O(^IBA(364.9,"C",IB399,"")),STOP=1 Q  ; found one originating from ACC encounter
 . I $$GET1^DIQ(399,IB399,34,"I") S IB399=$$GET1^DIQ(399,IB399,34,"I") Q   ; AUTO-PROCESSED FROM
 . I $$GET1^DIQ(399,IB399,30,"I") S IB399=$$GET1^DIQ(399,IB399,30,"I") Q   ; BILL CLONED FROM
 . I $$GET1^DIQ(399,IB399,.15,"I") S IB399=$$GET1^DIQ(399,IB399,.15,"I") Q   ; BILL COPIED FROM
 . S STOP=1  ; traced it back as far as possible so nothing to see here folks - exit gracefully
 Q ENCOUNTER
 ;
LASTONE(IB399) ; see if this claim spawned any claim that wasn't cancelled
 ;
 ; Input:
 ;    IB399 - IEN 399
 ;
 ; Returns
 ;    0^last claim found (CANCELLED)
 ;    1^last claim found (NOT CANCELLED)
 ;
 N STOP,RETURN,LAST
 S (STOP,RETURN)=0
 S LAST=IB399
 F  D  Q:STOP
 . I $$GET1^DIQ(399,IB399,.13,"I")'=7 S STOP=1 S RETURN="1^"_IB399 Q  ; if the claim is not cancelled then this seems like a good place to stop.
 . I $$GET1^DIQ(399,IB399,29,"I") S LAST=IB399,IB399=$$GET1^DIQ(399,IB399,29,"I") Q   ; BILL CLONED TO
 . S STOP=1  ; traced it back as far as possible so nothing to see here folks - exit gracefully
 Q $S(+RETURN:RETURN,1:RETURN_U_LAST)
 ;
PUT(RESULT,ARG) ; successful posting of ACC X12 encounter data to Sql database for PowerBI ACC Reconciliation report
 ;; update data field in file 364.9
 N IBIEN,RES
 K RESULT
 D DTNOLF^DICRW
 ; Get IEN for Claim File 399
 S IBIEN=$G(ARG("IEN364.9")) ;$G not necessary for VistaLink provides the parameters defined
 I IBIEN="" S IBIEN=$G(ARG("IEN3649"))
 ; execute code to set claim status as received at FSC
 S RES=1
 I IBIEN="" S RES=0
 I '$D(^IBA(364.9,IBIEN,0)) S RES=0
 I RES=1 D
 . N DA,D0,DR,DIE,DIC
 . S DA=IBIEN
 . S DR=".21////0"
 . S DR=DR_";.32////"_$$NOW^XLFDT   ;WCJ;EBILL-5901 last sucessful extract date/time
 . S DIE="^IBA(364.9,"
 . D ^DIE
 . Q
 S RES("site")=$P($$SITE^VASITE(),"^",3)
 S RES("ien")=IBIEN
 S RES("status")=RES  ;result of update
 D ENCODE^XLFJSONE("RES","RESULT")   ;ICR #6682 (Supported)
 D FINISH
 Q
 ;
FIND ;
 S D0=0 F  S D0=$O(^IBA(364.9,D0)) Q:'D0  K CT S CT=0 D  I CT>2 W !,D0,! ;ZW CT
 . S CN=$P($G(^IBA(364.9,D0,2)),"^",2)
 . Q:'CN
 . ;
 . I $P($G(^DGCR(399,CN,0)),U,13)'=7 D
 .. I $D(^IBM(361.1,"B",CN)) D CNT(CN,.CT)
 . S CN=+$G(^DGCR(399,CN,"S1"))
 . Q:'CN
 . ;
 . I $P($G(^DGCR(399,CN,0)),U,13)'=7 D
 .. I $D(^IBM(361.1,"B",CN)) D CNT(CN,.CT)
 . S CN=+$G(^DGCR(399,CN,"S1"))
 . Q:'CN
 . ;
 . I $P($G(^DGCR(399,CN,0)),U,13)'=7 D
 .. I $D(^IBM(361.1,"B",CN)) D CNT(CN,.CT)
 . S CN=+$G(^DGCR(399,CN,"S1"))
 . Q:'CN
 . ;
 . I $P($G(^DGCR(399,CN,0)),U,13)'=7 D
 .. I $D(^IBM(361.1,"B",CN)) D CNT(CN,.CT)
 . S CN=+$G(^DGCR(399,CN,"S1"))
 . Q:'CN
 .;
 . I $P($G(^DGCR(399,CN,0)),U,13)'=7 D
 .. I $D(^IBM(361.1,"B",CN)) D CNT(CN,.CT)
 . S CN=+$G(^DGCR(399,CN,"S1"))
 . Q:'CN
 . ;
 . I $P($G(^DGCR(399,CN,0)),U,13)'=7 D
 .. I $D(^IBM(361.1,"B",CN)) D CNT(CN,.CT)
 Q
 ;
CNT(CN,CT) ;
 N EOB,TYPE
 S EOB=0
 F  S EOB=$O(^IBM(361.1,"B",CN,EOB)) Q:'EOB  D
 .S TYPE=+$P($G(^IBM(361.1,EOB,0)),U,4)
 .S CT(TYPE)=$G(CT(TYPE))+1
 .S CT=$G(CT)+1
 Q
