use aiken/collection/list
use cardano/address.{Address, VerificationKey}
use cardano/assets.{from_lovelace, lovelace_of}
use cardano/transaction.{
  Input, NoDatum, Output, OutputReference, Transaction, placeholder,
}

pub type Datum {
  receiver: ByteArray,
  amount: Int,
}

fn is_receiver(out: Output, receiver: ByteArray) -> Bool {
  when out.address.payment_credential is {
    VerificationKey(pkh) -> pkh == receiver
    _ -> False
  }
}

fn check_receiver_and_amount(d: Datum, tx: Transaction) -> Bool {
  list.any(
    tx.outputs,
    fn(out: Output) {
      let ok_receiver = is_receiver(out, d.receiver)
      ok_receiver && lovelace_of(out.value) >= d.amount
    },
  )
}

validator request_loan {
  spend(
    datum: Option<Datum>,
    _redeemer: Void,
    _utxo: OutputReference,
    self: Transaction,
  ) {
    expect Some(d) = datum
    check_receiver_and_amount(d, self)
  }

  else(_) {
    fail
  }
}

const acreedor_hash: ByteArray = #"aabbcc"

fn make_datum(amount: Int) -> Datum {
  Datum { receiver: acreedor_hash, amount }
}

pub fn make_output(receiver_pkh: ByteArray, lovelaces: Int) -> Output {
  Output {
    address: Address {
      payment_credential: VerificationKey(receiver_pkh),
      stake_credential: None,
    },
    value: from_lovelace(lovelaces),
    datum: NoDatum,
    reference_script: None,
  }
}

pub fn make_input(
  tx_hash: ByteArray,
  idx: Int,
  receiver_pkh: ByteArray,
  lovelaces: Int,
) -> Input {
  Input {
    output_reference: OutputReference {
      transaction_id: tx_hash,
      output_index: idx,
    },
    output: make_output(receiver_pkh, lovelaces),
  }
}

pub fn make_tx(inputs: List<Input>, outputs: List<Output>) -> Transaction {
  Transaction { ..placeholder, inputs, outputs }
}

test double_satisfaction_with_inputs() {
  let datum1 = make_datum(100)
  let datum2 = make_datum(150)

  let input_1 = make_input(#"11", 0, acreedor_hash, 100)
  let input_2 = make_input(#"22", 1, acreedor_hash, 150)

  let out_unico = make_output(acreedor_hash, 150)

  let tx = make_tx([input_1, input_2], [out_unico])

  let input_1_ok = check_receiver_and_amount(datum1, tx)
  let input_2_ok = check_receiver_and_amount(datum2, tx)

  input_1_ok && input_2_ok
}
