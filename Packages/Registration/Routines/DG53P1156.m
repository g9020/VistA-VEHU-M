DG53P1156 ;ALB/JDG - UPDATE MISSING HISTORY COMMENTS; Oct 20, 2025@10:20:27
 ;;5.3;Registration;**1156**;Aug 13, 1993;Build 4
 ;
 ;
 ; This routine scans the PRF ASSIGNMENT HISTORY file (#26.14)
 ; and ensures a HISTORY COMMENT exists for each entry. The
 ; comment used is determined by the current ACTION (#.03)
 ; field value.
 ;
 ; ACTION (#.03) status may be:
 ; 1 = NEW ASSIGNMENT
 ; 2 = CONTINUE
 ; 3 = INACTIVE
 ; 4 = REACTIVATE
 ; 5 = ENTERED IN ERROR
 ; 6 = DBRS#/OTHER FIELD UPDATE
 ; 7 = REFRESH INACTIVE
 ; 8 = REFRESH ACTIVE
 ;------------------------------------
 ;
 Q
 ;
EN ; scans PRF ASSIGNMENT HISTORY (#26.14) file to ensure a HISTORY COMMENT exists for every record
 ;
 N DGPFIEN,DGPFACTS,DGPFDTE,DGPFCMNT,DGPFCNT,DGPFCNTE,DGPFNOD
 N DGPFPACH,DGPFHSCT,DGPFMSG,DGPFMSG2,DGPFCMT0
 S (DGPFCNT,DGPFCNTE)=0
 S DGPFPACH="DG*5.3*1156"
 S DGPFDTE=$$HTE^XLFDT($H,1)
 D BMES^XPDUTL("--- Checking PRF ASSIGNMENT HISTORY file for missing HISTORY COMMENTS ---")
 D BMES^XPDUTL(" ")
 S DGPFIEN=0 F  S DGPFIEN=+$O(^DGPF(26.14,DGPFIEN)) Q:'DGPFIEN  D
 . S DGPFNOD=$G(^DGPF(26.14,DGPFIEN,0)) Q:DGPFNOD=""
 . S DGPFACTS=$P(DGPFNOD,U,3) ; ACTION (#.03)
 . Q:DGPFACTS=""  ; quit if no action
 . S DGPFHSCT=$O(^DGPF(26.14,DGPFIEN,1,0)) ; check if comment already exists
 . Q:DGPFHSCT
 . ;
 . ; Determine comment based on ACTION
 . I DGPFACTS<=4 D
 . . S DGPFCMT0=$S(DGPFACTS=1:"NEW ASSIGNMENT",DGPFACTS=2:"CONTINUE",DGPFACTS=3:"INACTIVE",DGPFACTS=4:"REACTIVATE",1:"")
 . I DGPFACTS>=5 D
 . . S DGPFCMT0=$S(DGPFACTS=5:"ENTERED IN ERROR",DGPFACTS=6:"DBRS#/OTHER FIELD UPDATE",DGPFACTS=7:"REFRESH INACTIVE",DGPFACTS=8:"REFRESH ACTIVE",1:"")
 . S DGPFCMNT="'"_DGPFCMT0_"' comment added via patch "_DGPFPACH_"."
 . ;
 . ; Add comment to HISTORY COMMENTS (word-processing) field
 . N DGPFERR,DGPFWP
 . S DGPFMSG(1)="Error filing comment to record #"_DGPFIEN
 . S DGPFMSG2(1)="Comment added to PRF ASSIGNMENT #"_DGPFIEN_" dated "_DGPFDTE_"."
 . S DGPFWP(1)=DGPFCMNT
 . D WP^DIE(26.14,DGPFIEN_",",1,"A","DGPFWP","DGPFERR")
 . I $D(DGPFERR) D  Q
 . . S DGPFCNTE=DGPFCNTE+1
 . . D MES^XPDUTL(.DGPFMSG) ;display error message
 . S DGPFCNT=DGPFCNT+1
 . D MES^XPDUTL(.DGPFMSG2) ;display success message
 ;
 D BMES^XPDUTL("Process complete. "_(DGPFCNT+DGPFCNTE)_" total record(s) evaluated.")
 D BMES^XPDUTL(DGPFCNT_" new comment(s) added to existing PRF record(s). "_DGPFCNTE_" PRF")
 D BMES^XPDUTL("record(s) failed to update properly.")
 D BMES^XPDUTL(" ")
 D BMES^XPDUTL("--- Done ---")
 Q
