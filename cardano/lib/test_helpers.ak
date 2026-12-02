use aiken/fuzz
use cardano/address.{Address, Script, VerificationKey}
use cardano/assets.{from_lovelace}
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

// Funciones constructoras para testing
//---------------------------------------------------------------------

pub const loan_script_hash: ByteArray = #"aaaa"

pub const nft_script_hash: ByteArray = #"bbbb"

pub const deudor_hash: ByteArray = #"ddee"

pub const acreedor_hash: ByteArray = #"aacc"

pub fn make_datum(amount: Int) -> ReceiverDatum {
  ReceiverDatum { receiver: deudor_hash, amount }
}

//Crea el output de una tx con un destinatario
pub fn make_output_for_tx(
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

//Crea el output de un input, es decir, el input es el resultado de este output
pub fn make_output_for_input(script_hash: ByteArray, lovelaces: Int) -> Output {
  Output {
    address: Address {
      payment_credential: Script(script_hash),
      stake_credential: None,
    },
    value: from_lovelace(lovelaces),
    datum: NoDatum,
    reference_script: None,
  }
}

//Crea el input de los contratos tomando el hash del mismo y el monto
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
    output: make_output_for_input(script_hash, lovelaces),
  }
}

pub fn make_input_for_borrower(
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
    output: make_output_for_tx(receiver_pkh, lovelaces, NoDatum),
  }
}

pub fn make_tx(inputs: List<Input>, outputs: List<Output>) -> Transaction {
  Transaction { ..placeholder, inputs, outputs }
}

// Setups reutilizables para tests
//---------------------------------------------------------------------

//Crea el setup para hacer una Tx con un inputs, permitiendo atar o no el output
//El hash es la direccion del contrato de origen del input

pub fn setup_single_input(
  output_attached: Bool,
  hash: ByteArray,
  loan: Int,
  amount: Int,
) -> (ReceiverDatum, OutputReference, Transaction, Redeemer) {
  let datum_loan = make_datum(loan)
  let input_deudor = make_input(#"11", 0, hash, 0)

  let input_acreedor = make_input_for_borrower(#"22", 0, acreedor_hash, amount)

  let datum = if output_attached {
    InlineDatum(input_deudor.output_reference)
  } else {
    NoDatum
  }

  let out = make_output_for_tx(deudor_hash, 100, datum)

  (
    datum_loan,
    input_deudor.output_reference,
    make_tx([input_deudor, input_acreedor], [out]),
    Redeemer { output_index: 0 },
  )
}

//Crea el setup para hacer una Tx con dos inputs, permitiendo atar o no el output
//Los hashes son las direcciones de los contratos de origen de los inputs
pub fn setup_two_inputs(
  output_attached: Bool,
  hash1: ByteArray,
  hash2: ByteArray,
  loan1: Int,
  loan2: Int,
  amount: Int,
) -> (
  ReceiverDatum,
  ReceiverDatum,
  OutputReference,
  OutputReference,
  Transaction,
  Redeemer,
) {
  let datum_1 = make_datum(loan1)
  let datum_2 = make_datum(loan2)

  let input_deudor1 = make_input(#"11", 0, hash1, 0)
  let input_deudor2 = make_input(#"22", 1, hash2, 0)

  let input_acreedor = make_input_for_borrower(#"33", 0, acreedor_hash, amount)

  let datum = if output_attached {
    InlineDatum(input_deudor1.output_reference)
  } else {
    NoDatum
  }

  let out_unico = make_output_for_tx(deudor_hash, 150, datum)

  let tx = make_tx([input_deudor1, input_deudor2, input_acreedor], [out_unico])
  let redeemer = Redeemer { output_index: 0 }

  (
    datum_1,
    datum_2,
    input_deudor1.output_reference,
    input_deudor2.output_reference,
    tx,
    redeemer,
  )
}

// Genera (amount1, amount2) aleatorios
pub fn triple_int_fuzzer() -> Fuzzer<(Int, Int, Int)> {
  let gen = fuzz.int_between(1, 1000)

  fuzz.map(
    fuzz.both(gen, fuzz.both(gen, gen)),
    fn(datos) {
      let (a, (b, c)) = datos
      (a, b, c)
    },
  )
}
