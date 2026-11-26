#!/bin/bash
# Staged production, step 0 (agent L5): regenerate one statement tree of f1 per array task.
# usage: bsub ... -J "l5reg[1-N]" bash job_regen.sh TASKFILE
# TASKFILE lines: IDX CERTNAME CLASS GOFF RUNDIR F1DIR SPEC <arguments of gen_f1.py>
# The certificate goes to $PROD/certs/CLASS/CERTNAME; a task whose certificate exists is skipped.
source /etc/profile >/dev/null 2>&1
ml rcs >/dev/null 2>&1
PROD=$HOME/sq26/l5_prod
line=$(awk -v i=$LSB_JOBINDEX '$1==i{print; exit}' $1)
if [ -z "$line" ]; then echo "no task $LSB_JOBINDEX"; exit 0; fi
echo "$line" > /dev/null
read -r IDX CERT CLS GOFF RUNDIR F1DIR SPEC REST <<< "$line"
C=$PROD/certs/$CLS; W=$C/w$IDX
mkdir -p $C
if [ -s $C/$CERT ]; then echo "skip $CERT: exists"; exit 0; fi
rm -rf $W; mkdir -p $W/certs $W/chk
RUNDIR=$(eval echo $RUNDIR)
echo "START $(date +%T) host=$(hostname) $CERT"
( cd $RUNDIR && python3 gen_f1.py $F1DIR $SPEC $W/rec.jsonl $REST --chk $W/chk --work $W/certs --keep ) > $W/regen.out 2>&1 < /dev/null
rc=$?
if [ -s $W/certs/$CERT ]; then
  mv $W/certs/$CERT $C/$CERT.tmp && mv -f $C/$CERT.tmp $C/$CERT
  cat $W/rec.jsonl >> $C/rec_all.jsonl 2>/dev/null
  echo "REGEN $CERT ok rc=$rc sha256=$(sha256sum $C/$CERT | cut -c1-16) bytes=$(stat -c %s $C/$CERT) $(date +%T)"
  rm -rf $W
  exit 0
else
  echo "REGEN $CERT FAILED rc=$rc files=$(ls $W/certs | tr '\n' ' ')"; tail -5 $W/regen.out
  exit 1
fi
