use aiken/collection/list
use cardano/address.{Address, }
use cardano/assets.{from_lovelace, lovelace_of}
use cardano/transaction.{
  NoDatum, Output, OutputReference, Transaction, placeholder,
}

pub type Datum {
  receiver: ByteArray,
  amount: Int,
}

fn is_receiver(out: Output, receiver: ByteArray) -> Bool {
  when out.address.payment_credential is {
    credential == receiver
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
  Datum { receiver: acreedor_hash, amount: amount }
}

pub fn make_output(credential: ByteArray, lovelaces: Int) -> Output {
  Output {
    address: Address {
      payment_credential: credential,
      stake_credential: None,
    },
    value: from_lovelace(lovelaces),
    datum: NoDatum,
    reference_script: None,
  }
}

pub fn make_tx(outputs: List<Output>) -> Transaction {
  Transaction { ..placeholder, outputs: outputs }
}

test double_satisfaction() {
  let d1 = make_datum(100)
  let d2 = make_datum(150)

  // Una sola salida de 100 lovelaces hacia acreedor_hash
  let tx = make_tx([make_output(acreedor_hash, 100)])

  // Dos entradas con el mismo datum comparten la misma salida de 100
  let input_1_ok = check_receiver_and_amount(d1, tx)
  let input_2_ok = check_receiver_and_amount(d2, tx)

  input_1_ok && input_2_ok
}