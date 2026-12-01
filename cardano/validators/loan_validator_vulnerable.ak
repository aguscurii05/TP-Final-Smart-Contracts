use aiken/collection/list
use cardano/address.{Address, VerificationKey}
use cardano/assets.{from_lovelace, lovelace_of}
use cardano/transaction.{
  Input, NoDatum, Output, OutputReference, Transaction, placeholder,
}

// Definicion de datatypes
//---------------------------------------------------------------------
pub type Datum {
  receiver: ByteArray,
  amount: Int,
}

pub type Redeemer {
  output_index: Int,
}

// Chequeos del validador de prestamos y nft
//---------------------------------------------------------------------
fn is_receiver(out: Output, receiver: ByteArray) -> Bool {
  when out.address.payment_credential is {
    VerificationKey(pkh) -> pkh == receiver
    _ -> False
  }
}

fn check_receiver_and_amount(d: Datum, r: Redeemer, tx: Transaction) -> Bool {
  expect Some(out) = list.at(tx.outputs, r.output_index)
  let ok_receiver = is_receiver(out, d.receiver)
  let ok_amount = lovelace_of(out.value) >= d.amount
  ok_receiver && ok_amount
}

//Por ahora check_payment hace lo mismo
fn check_payment(d: Datum, r: Redeemer, tx: Transaction) -> Bool {
  expect Some(out) = list.at(tx.outputs, r.output_index)
  let ok_receiver = is_receiver(out, d.receiver)
  let ok_amount = lovelace_of(out.value) >= d.amount
  ok_receiver && ok_amount
}

// Validator prestamos
//---------------------------------------------------------------------

validator request_loan {
  spend(
    datum: Option<Datum>,
    redeemer: Redeemer,
    _utxo: OutputReference,
    self: Transaction,
  ) {
    expect Some(d) = datum
    check_receiver_and_amount(d, redeemer, self)
  }

  else(_) {
    fail
  }
}

// Validator Venta de NFT
//---------------------------------------------------------------------

validator nft_seller {
  spend(
    datum: Option<Datum>,
    redeemer: Redeemer,
    _utxo: OutputReference,
    self: Transaction,
  ) {
    expect Some(d) = datum
    check_payment(d, redeemer, self)
  }

  else(_) {
    fail
  }
}

// Funciones constructoras para testing
//---------------------------------------------------------------------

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


// Setups reutilizables para tests
//---------------------------------------------------------------------

fn setup_single_input() -> (Datum, Transaction, Redeemer) {
  let datum = make_datum(100)
  let input = make_input(#"11", 0, acreedor_hash, 100)
  let out = make_output(acreedor_hash, 150)

  (datum, make_tx([input], [out]), Redeemer { output_index: 0 })
}

fn setup_two_inputs() -> (Datum, Datum, Transaction, Redeemer) {
  let datum_1 = make_datum(100)
  let datum_2 = make_datum(150)

  let input_1 = make_input(#"11", 0, acreedor_hash, 100)
  let input_2 = make_input(#"22", 1, acreedor_hash, 150)
  let out_unico = make_output(acreedor_hash, 150)

  let tx = make_tx([input_1, input_2], [out_unico])
  let redeemer = Redeemer { output_index: 0 }

  (datum_1, datum_2, tx, redeemer)
}

// Tests
//---------------------------------------------------------------------

test loan_with_only_one_input() {
  let (datum_loan, tx, redeemer) = setup_single_input()

  check_receiver_and_amount(datum_loan, redeemer, tx)
}

test double_satisfaction_with_two_loans() {
  let (datum_loan1, datum_loan2, tx, redeemer) = setup_two_inputs()

  //Acepta la tx para dos prestamos con un solo output (!)
  check_receiver_and_amount(datum_loan1, redeemer, tx) &&
  check_receiver_and_amount(datum_loan2, redeemer, tx)
}

test double_satisfaction_with_loan_and_nft_vulnerable() {
  let (datum_loan, datum_nft, tx, redeemer) = setup_two_inputs()

  //Acepta la tx para un prestamo y una venta de nft con un solo output (!)
  check_receiver_and_amount(datum_loan, redeemer, tx) &&
  check_payment(datum_nft, redeemer, tx)
}
