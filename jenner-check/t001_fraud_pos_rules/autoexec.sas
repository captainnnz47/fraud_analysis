/* cap input rows for the captured run */
options obs=100;

/* stand-in for the original disk.txn_data_v9 (26 MB, not shipped): a small generated sample with the same columns */
libname disk '.';
data disk.txn_data_v9;
  length txn_id 8 card_num 8 product $4 Txn_type $10 decision $8 fraud $3 cty $20 MCC 8 amount 8 timestamp 8;
  format timestamp datetime20.;
  txn_id = 0;
  /* card 1001: ten grocery purchases, 8 hours apart, from 30APR2020 (inside the rule's training window) */
  do k = 0 to 9;
    txn_id + 1; card_num = 1001; product = 'POS'; Txn_type = 'Purchase'; decision = 'Approve'; fraud = 'Yes';
    cty = 'North Yrko'; MCC = 7055; amount = 120 + k;
    timestamp = dhms(mdy(4,30,2020),8,0,0) + k*8*3600; output;
  end;
  /* card 1003: eight grocery purchases, 6 hours apart, from 05MAY2020 (validation period) */
  do k = 0 to 7;
    txn_id + 1; card_num = 1003; product = 'POS'; Txn_type = 'Purchase'; decision = 'Approve'; fraud = ifc(k>=5,'No','Yes');
    cty = 'North York Ctr'; MCC = 7055; amount = 110 + k;
    timestamp = dhms(mdy(5,5,2020),0,0,0) + k*6*3600; output;
  end;
  /* card 1002: other merchants and channels */
  do k = 0 to 7;
    txn_id + 1; card_num = 1002; product = ifc(mod(k,2)=0,'POS','ATM'); Txn_type = ifc(mod(k,2)=0,'Purchase','Withdrawal');
    decision = ifc(mod(k,3)=0,'Decline','Approve'); fraud = 'No';
    cty = ifc(mod(k,2)=0,'Toronto','Markham');
    MCC = choosen(k+1, 6011, 2314, 2600, 3300, 4408, 6237, 6845, 9202);
    amount = 25 + k*10;
    timestamp = dhms(mdy(5,1,2020),12,0,0) + k*12*3600; output;
  end;
  drop k;
run;
