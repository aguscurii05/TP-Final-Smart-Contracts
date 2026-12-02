use aiken/collection/list
use cardano/address.{Address, Script, VerificationKey}
use cardano/assets.{lovelace_of}
use cardano/transaction.{InlineDatum, Output, OutputReference, Transaction}
use nft_seller.{check_payment}
use test_helpers.{
  ReceiverDatum, Redeemer, loan_script_hash, nft_script_hash, setup_single_input,
  setup_two_inputs,triple_int_fuzzer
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
  list.all(
    tx.inputs,
    fn(input) {
      when input.output.address.payment_credential is {
        Script(_) -> input.output_reference == utxo
        VerificationKey(_) -> True
      }
    },
  )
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

// Tests
//---------------------------------------------------------------------

test loan_with_only_one_input() {
  let (datum_loan, output_reference, tx, redeemer) = setup_single_input(
    True,
    loan_script_hash,
    100,
    100,
  )

  //Acepta la tx
  check_receiver_and_amount(datum_loan, redeemer, output_reference, tx) && only_own_script_input(
    output_reference,
    tx,
  )
}

test double_satisfaction_fails_with_two_loans() fail {
  let  
      (
        datum_loan1,
        datum_loan2,
        output_reference1,
        output_reference2,
        tx,
        redeemer,
      )
    = setup_two_inputs(True, loan_script_hash, loan_script_hash, 100, 150, 250)

  //Falla por que el segundo prestamo no esta atado al input
  check_receiver_and_amount(datum_loan1, redeemer, output_reference1, tx) && only_own_script_input(
    output_reference1,
    tx,
  ) && check_receiver_and_amount(datum_loan2, redeemer, output_reference2, tx) && only_own_script_input(
    output_reference2,
    tx,
  )
}

test double_satisfaction_fails_with_loan_and_nft_vulnerable() fail {
  let  
      (
        datum_loan,
        datum_nft,
        output_reference_loan,
        _output_reference_nft,
        tx,
        redeemer,
      )
    = setup_two_inputs(True, loan_script_hash, nft_script_hash,100, 150, 250)

  //Falla el prestamo y la tx no se acepta
  check_receiver_and_amount(datum_loan, redeemer, output_reference_loan, tx) && only_own_script_input(
    output_reference_loan,
    tx,
  ) && check_payment(datum_nft, redeemer, tx)
}
test fuzzer_with_two_loans(
  (loan1, loan2, amount_borrowed) via triple_int_fuzzer(),
) {
  let (
    datum_loan1,
    datum_loan2,
    output_reference1,
    output_reference2,
    tx,
    redeemer,
  ) =
    setup_two_inputs(
      True,
      loan_script_hash,
      loan_script_hash,
      loan1,
      loan2,
      amount_borrowed,
    )

  let logra_robar =
    check_receiver_and_amount(datum_loan1, redeemer,output_reference1, tx) && check_receiver_and_amount(
      datum_loan2,
      redeemer,output_reference2,
      tx,
    ) && amount_borrowed < loan1 + loan2

  !logra_robar
}

test fuzzer_loan_and_nft(
  (loan1, loan2, amount_borrowed) via triple_int_fuzzer(),
) {
  let (
    datum_loan1,
    datum_loan2,
    output_reference1,
    _output_reference2,
    tx,
    redeemer,
  ) =
    setup_two_inputs(
      True,
      loan_script_hash,
      nft_script_hash,
      loan1,
      loan2,
      amount_borrowed,
    )

  let logra_robar =
    check_receiver_and_amount(datum_loan1, redeemer,output_reference1 ,tx) && only_own_script_input(output_reference1,tx) && check_payment(
      datum_loan2,
      redeemer,
      tx,
    ) && amount_borrowed < loan1 + loan2

  !logra_robar
}
