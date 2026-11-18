IBY855PO ;EDE/TPF - POST-INSTALL FOR IB*2.0*855 ;Jun 30, 2026
 ;;2.0;INTEGRATED BILLING;**855**;21-MAR-94;Build 8
 ;;Per VA Directive 6402, this routine should not be modified.
 ;
 ; IA# 10141 - MES^XPDUTL
 ; 
 ;
EN ;Entry Point
 N IBA
 S IBA(2)="IB*2*855 Post-Install...",(IBA(1),IBA(3))=" " D MES^XPDUTL(.IBA) K IBA
 D IBTASP       ;UPDATE IB TAS PARAMETER FILE
 D QTHEM
 Q
 ;
 ;
IBTASP ;remove ACC_PROF_FACILITY_TYPE_NOPTF, add ACC_PROF_FACILITY_TYPE_INPAT
 ;
 N DA,DIK,X,Y,IBA,XX,ERROR
 ;
 I '$O(^IBA(364.991,"B","ACC_CRR_AFTERHOURS",0)) D    ;WCJ;EBILL-5901
 . K DA,IBA,XX,ERROR
 . S IBA(364.991,"+1,",.01)="ACC_CRR_AFTERHOURS"
 . S IBA(364.991,"+1,",.02)="This field is HHMM format of when 'off hours' begins.  It is used by the BI extract for file 364.9."
 . S IBA(364.991,"+1,",.1)="1600"
 . D UPDATE^DIE("","IBA","XX","ERROR")
 ;
 D MES^XPDUTL("IB TAS PARAMETERS file updated.")
 Q
 ;
QTHEM ; resend all the BI entries again (except for dupes and purged entries) so that the new report data elements are picked up.
 ;
 D MES^XPDUTL("Queueing up all encounters to get the new reporting fields.")
 ;
 I $$PROD^XUPROD(1)!($P($$SITE^VASITE,U,3)=654) D   ; only queue in prod or at IOC site
 . D EXTRACT^IBCE837ACC4
 ;
 D MES^XPDUTL("Encounters successfully queued.")
 Q
