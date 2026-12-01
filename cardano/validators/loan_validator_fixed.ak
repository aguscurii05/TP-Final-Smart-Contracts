use aiken/collection/list
use cardano/address.{Address, Script, VerificationKey}
use cardano/assets.{from_lovelace, lovelace_of}
use cardano/transaction.{
  Datum, InlineDatum, Input, NoDatum, Output, OutputReference, Transaction,
  placeholder,
}

// Definicion de datatypes
//---------------------------------------------------------------------
pub type ReceiverDatum {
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

fn check_receiver_and_amount(
  d: ReceiverDatum,
  r: Redeemer,
  utxo: OutputReference,
  tx: Transaction,
) -> Bool {
  expect Some(out) = list.at(tx.outputs, r.output_index)

  expect InlineDatum(raw_tag) = out.datum
  expect tag: OutputReference = raw_tag
  let ok_input_tagged_to_output = tag == utxo

  let ok_receiver = is_receiver(out, d.receiver)
  let ok_amount = lovelace_of(out.value) >= d.amount

  ok_receiver && ok_amount && ok_input_tagged_to_output
}

fn only_own_script_input(utxo: OutputReference, tx: Transaction) -> Bool {
  // 1. Buscamos en tx.inputs el UTxO exacto que disparó esta ejecución
  expect Some(own_input) = list.find(
    tx.inputs,
    fn(input) { input.output_reference == utxo },
  )

  // 2. Extraemos el hash de nuestro propio SC desde su credencial de pago
  expect Script(own_script_hash) = own_input.output.address.payment_credential

  // 3. Ningún otro input puede ser un Script (ni externo ni otro préstamo)
  list.all(
    tx.inputs,
    fn(input) {
      when input.output.address.payment_credential is {
        Script(hash) ->
          hash == own_script_hash && input.output_reference == utxo
        VerificationKey(_) -> True
      }
    },
  )
}

fn check_payment(d: ReceiverDatum, r: Redeemer, tx: Transaction) -> Bool {
  expect Some(out) = list.at(tx.outputs, r.output_index)
  let ok_receiver = is_receiver(out, d.receiver)
  let ok_amount = lovelace_of(out.value) >= d.amount
  ok_receiver && ok_amount
}

// Validator prestamos
//---------------------------------------------------------------------

validator request_loan {
  spend(
    datum: Option<ReceiverDatum>,
    redeemer: Redeemer,
    utxo: OutputReference,
    self: Transaction,
  ) {
    expect Some(d) = datum
    check_receiver_and_amount(d, redeemer, utxo, self) && only_own_script_input(
      utxo,
      self,
    )
  }

  else(_) {
    fail
  }
}

// Validator Venta de NFT
//---------------------------------------------------------------------

validator nft_seller {
  spend(
    datum: Option<ReceiverDatum>,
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
const loan_script_hash: ByteArray = #"aaaa"

const nft_script_hash: ByteArray = #"bbbb"

const acreedor_hash: ByteArray = #"aabbcc"

fn make_datum(amount: Int) -> ReceiverDatum {
  ReceiverDatum { receiver: acreedor_hash, amount }
}

pub fn make_output(
  receiver_pkh: ByteArray,
  lovelaces: Int,
  datum: Datum,
) -> Output {
  Output {
    address: Address {
      payment_credential: VerificationKey(receiver_pkh),
      stake_credential: None,
    },
    value: from_lovelace(lovelaces),
    datum,
    reference_script: None,
  }
}

pub fn make_input(
  tx_hash: ByteArray,
  idx: Int,
  script_hash: ByteArray,
  lovelaces: Int,
) -> Input {
  Input {
    output_reference: OutputReference {
      transaction_id: tx_hash,
      output_index: idx,
    },
    output: Output {
      address: Address {
        payment_credential: Script(script_hash),
        stake_credential: None,
      },
      value: from_lovelace(lovelaces),
      datum: NoDatum,
      reference_script: None,
    },
  }
}

pub fn make_tx(inputs: List<Input>, outputs: List<Output>) -> Transaction {
  Transaction { ..placeholder, inputs, outputs }
}

// Setups reutilizables para tests
//---------------------------------------------------------------------

fn setup_single_input() -> (
  ReceiverDatum,
  OutputReference,
  Transaction,
  Redeemer,
) {
  let datum = make_datum(100)
  let input = make_input(#"11", 0, loan_script_hash, 100)
  let out = make_output(acreedor_hash, 150, InlineDatum(input.output_reference))

  (
    datum,
    input.output_reference,
    make_tx([input], [out]),
    Redeemer { output_index: 0 },
  )
}

fn setup_two_inputs(
  hash1: ByteArray,
  hash2: ByteArray,
) -> (
  ReceiverDatum,
  ReceiverDatum,
  OutputReference,
  OutputReference,
  Transaction,
  Redeemer,
) {
  let datum_1 = make_datum(100)
  let datum_2 = make_datum(150)

  let input_1 = make_input(#"11", 0, hash1, 100)
  let input_2 = make_input(#"22", 1, hash2, 150)

  //Ato el output a uno solo de los inputs, solucion basica para Double Satisfaction
  let out_unico = make_output(
    acreedor_hash,
    150,
    InlineDatum(input_1.output_reference),
  )

  let tx = make_tx([input_1, input_2], [out_unico])
  let redeemer = Redeemer { output_index: 0 }

  (
    datum_1,
    datum_2,
    input_1.output_reference,
    input_2.output_reference,
    tx,
    redeemer,
  )
}

// Tests
//---------------------------------------------------------------------

test loan_with_only_one_input() {
  let (datum_loan, output_reference, tx, redeemer) = setup_single_input()

  check_receiver_and_amount(datum_loan, redeemer, output_reference, tx)
}

test double_satisfaction_fails_with_two_loans() {
  let  
      (
        datum_loan1,
        datum_loan2,
        output_reference1,
        output_reference2,
        tx,
        redeemer,
      )
    = setup_two_inputs(loan_script_hash, nft_script_hash)

  //Acepta la tx para uno de los prestamos, soluciona parcialmente Double Satisfaction
  check_receiver_and_amount(datum_loan1, redeemer, output_reference1, tx) && !check_receiver_and_amount(
    datum_loan2,
    redeemer,
    output_reference2,
    tx,
  )
}

test double_satisfaction_fails_with_loan_and_nft_vulnerable() {
  let  
      (
        datum_loan,
        datum_nft,
        output_reference_loan,
        _output_reference_nft,
        tx,
        redeemer,
      )
    = setup_two_inputs(loan_script_hash, nft_script_hash)

  //Falla el prestamo y la tx no se acepta
  check_receiver_and_amount(datum_loan, redeemer, output_reference_loan, tx) &&
  !only_own_script_input(output_reference_loan,tx) &&
  check_payment(datum_nft,redeemer,tx)
}
