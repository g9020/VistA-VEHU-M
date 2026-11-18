DVBABAT ;DLS/DEK - CAPRI Audit Trail RPCs ; 10/26/26 2:36pm
 ;;2.7;AMIE;**53,258**;Apr 10, 1995;Build 27
 ;
 ;
 Q
NUM(Y)   ;Number of Audit Trail Entries
 ; Y - (by reference) to return 'count'         
 S Y=+$P($G(^DIZ(395.98,0)),U,4)
 Q
 ;CAPRI-28548 CP 9/17/26
LST(Y,ZIEN,ZCNT,DVBSSNR)        ;Return list of Audit Trail Entries in 395.98
 ; Y - (by reference) - Name of the 'results' Array
 ;   Y(0) is NXT^CNT
 ;       NXT=IEN to begin NEXT fetch (0 if No More)
 ;       CNT=count fetched
 ;   Y(1) - Y(CNT) based on ZIEN and ZCNT
 ; ZIEN - IEN from where to start fetch (Default: 1)
 ; ZCNT - Quantity to fetch (Default: 100, -1 for ALL)
 N I,CNT,A0,A1,X,V0,V1,RO,TMP K ^TMP("DVBABAT",$J)
 S DVBSSNR=$G(DVBSSNR)
 S ZIEN=+$G(ZIEN) S:ZIEN<1 ZIEN=1
 S I=ZIEN-1,CNT=0,ZCNT=+$G(ZCNT,100)
 F  S I=$O(^DIZ(395.98,I)) Q:'I!(CNT=ZCNT)  D
 .S A0=$G(^(I,0)),A1=$G(^(1)),RO=$P(A1,U,6),TMP=+A0,(V0,V1)=""
 .I TMP S V0=$G(^VA(200,TMP,0)),V1=$G(^(1)) S:RO']"" RO=$$DIV(TMP)
 .S X=$P(V0,U,9) S:X]"" X=$G(^DIC(3.1,X,0))
 .S TMP=TMP_U_$P(V0,U)_U_$P(V1,U,9)_U_RO_U_X
 .S $P(A1,U,3)=$S($P(A1,U,3)="Y":"YES",1:"NO")
 .F X=2:1:4 S TMP=TMP_U_$P(A0,U,X)
 .F X=1:1:4 S TMP=TMP_U_$P(A1,U,X)
 .;CAPRI-28548 CP CAPRI-31187 CRA 258
 .I DVBSSNR=1,$P(TMP,U,8)=$P(TMP,U,12) S $P(TMP,U,3)="Redacted SSN",$P(TMP,U,8)="Redacted SSN",$P(TMP,U,12)="Redacted SSN"
 .I DVBSSNR=1,$P(TMP,U,8)'=$P(TMP,U,12) S $P(TMP,U,3)="Redacted SSN",$P(TMP,U,8)="Redacted SSN"
 .S CNT=CNT+1,^TMP("DVBABAT",$J,CNT)=TMP
 S ^TMP("DVBABAT",$J,0)=+I_U_CNT,Y=$NA(^TMP("DVBABAT",$J))
 Q
DIV(N)   ;fetch division
 S N=$S(N>0:$O(^VA(200,N,2,0)),1:"")
 Q $S(N]"":$P($G(^DIC(4,N,0)),U),1:"")
 ;
