use aiken/collection/list
use cardano/address.{VerificationKey}
use cardano/assets.{lovelace_of}
use cardano/transaction.{Output, Transaction}
use test_helpers.{ReceiverDatum, Redeemer}

fn is_receiver(out: Output, receiver: ByteArray) -> Bool {
  when out.address.payment_credential is {
    VerificationKey(pkh) -> pkh == receiver
    _ -> False
  }
}

pub fn check_payment(d: ReceiverDatum, r: Redeemer, tx: Transaction) -> Bool {
  expect Some(out) = list.at(tx.outputs, r.output_index)
  let ok_receiver = is_receiver(out, d.receiver)
  let ok_amount = lovelace_of(out.value) >= d.amount
  ok_receiver && ok_amount
}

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
