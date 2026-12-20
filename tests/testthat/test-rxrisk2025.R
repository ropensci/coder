test_that("updated Rx-Risk classcodes cover all 52 conditions", {
  expect_s3_class(rxrisk2025, "classcodes")
  expect_equal(nrow(rxrisk2025), 52)
  expect_identical(attr(rxrisk2025, "regexprs"), "atc")
  expect_length(attr(rxrisk2025, "indices"), 0)
  expect_false(anyDuplicated(rxrisk2025$group) > 0)
  expect_true(all(nzchar(rxrisk2025$atc)))
  codes <- c(
    "N07BB01", "R06AA01", "B01AA03", "N03AX12", "B01AC04", "N05AA01",
    "N05BA01", "C01AA05", "G04CA01", "N05AN01", "R03AA01", "C01EB17",
    "A06AA01", "R07AX02", "N06DA02", "N06AA01", "S01EA01", "A02BA01",
    "M04AA01", "A10AA01", "J05AF08", "J05AP07", "J05AE01", "H03AA01",
    "H03BA01", "C01DA02", "A07AA11", "C10AA01", "C02AA01", "V03AE01",
    "G04BD01", "M01AA01", "H02AB01", "A07EC01", "S01LA01", "L01AA01",
    "N02CA01", "L03AB07", "N07AA02", "N07BC01", "M05BA01", "N02AA01",
    "N03AX16", "N02BE01", "A09AA02", "N04AA01", "D05AA01", "C02KX01",
    "B03XA01", "N07BA01", "L04AD01", "J04AC01"
  )
  cl <- suppressMessages(classify(codes, rxrisk2025))
  expect_true(all(diag(cl)))
})

test_that("updated Rx-Risk identifies candidate ATC codes and exclusions", {
  codes <- c(
    "N07BB01", "R06AA01", "B01AA03", "B01AC09", "B01AD01",
    "N03AX12", "N03AX16", "N05AB04", "N05AN01", "N06AX12",
    "C01DA02", "C01DA14", "C01DA15", "C02KX01", "C02KA01",
    "A06AD11", "R07AX31", "S01LA01", "L04AA23", "N07AA02",
    "N07BC02", "N02BE01", "C03CA01", "C09AA01", "XXA06AD11"
  )
  cl <- suppressMessages(classify(codes, rxrisk2025))
  has <- function(code, group) unname(cl[code, group])

  expect_true(has("N07BB01", "Alcohol dependency"))
  expect_true(has("R06AA01", "Allergies"))
  expect_true(has("B01AA03", "Anticoagulants"))
  expect_false(has("B01AC09", "Anticoagulants"))
  expect_false(has("B01AD01", "Anticoagulants"))
  expect_false(has("B01AC09", "Antiplatelets"))
  expect_true(has("N03AX12", "Antiepileptics"))
  expect_false(has("N03AX16", "Antiepileptics"))
  expect_true(has("N03AX16", "Pain - Gabapentinoid"))
  expect_false(has("N05AB04", "Antipsychotics"))
  expect_false(has("N05AN01", "Antipsychotics"))
  expect_true(has("N05AN01", "Bipolar disorder"))
  expect_false(has("N06AX12", "Depression"))
  expect_true(has("N06AX12", "Smoking cessation"))
  expect_true(has("C01DA02", "Ischaemic heart disease (IHD): angina"))
  expect_true(has("C01DA14", "Ischaemic heart disease (IHD): angina"))
  expect_false(has("C01DA15", "Ischaemic heart disease (IHD): angina"))
  expect_false(has("C02KX01", "Hypertension"))
  expect_true(has("C02KX01", "Pulmonary hypertension"))
  expect_true(has("C02KA01", "Hypertension"))
  expect_true(has("A06AD11", "Constipation"))
  expect_true(has("R07AX31", "Cystic fibrosis"))
  expect_true(has("S01LA01", "Macular degeneration"))
  expect_true(has("L04AA23", "Multiple sclerosis"))
  expect_true(has("N07AA02", "Myasthenia gravis"))
  expect_true(has("N07BC02", "Opioid dependence"))
  expect_true(has("N02BE01", "Pain - Paracetamol"))
  expect_true(has("C03CA01", "Congestive heart failure"))
  expect_true(has("C09AA01", "Congestive heart failure"))
  expect_false(has("XXA06AD11", "Constipation"))
})

test_that("additional restrictions are informational", {
  restricted <- c(
    "Allergies", "Benign prostatic hyperplasia (BPH)",
    "Congestive heart failure", "Hepatitis B",
    "Human immunodeficiency virus (HIV)", "Hypertension",
    "Pain - Gabapentinoid", "Pulmonary hypertension"
  )
  expect_true(all(!is.na(rxrisk2025$restrictions[
    match(restricted, rxrisk2025$group)
  ])))
  expect_false("condition" %in% names(rxrisk2025))
})
