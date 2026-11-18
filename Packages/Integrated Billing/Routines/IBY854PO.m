IBY854PO ;MNTVBB/DMR - IB*2.0*854 POST INIT: E INDEX ; Dec 9, 2024@11:09
 ;;2.0;INTEGRATED BILLING;**854**;21-MAR-94;Build 4
 ;;Per VA Directive 6402, this routine should not be modified.
 Q
 ;
POST ;
 ;
 D BMES^XPDUTL(" >>  Start of the Post-Initialization routine for IB*2.0*854")
 D CREATEIDX ;
 D BMES^XPDUTL(" >>  End of the Post-Initialization routine for IB*2.0*854")
 Q
 ;
CREATEIDX() ;
 ;
 N DIK,X,Y
 D BMES^XPDUTL("       Creating index AUPD on the INTEGRATED BILLING ACTION")
 S DIK="^IB(",DIK(1)="14^AUPD" D ENALL^DIK
 Q
