# 90-Day Customer Inactivity Label Definition

## Purpose

This label identifies customers who had no subsequent delivered
order during a defined 90-day observation period.

It represents observed inactivity and must not be interpreted
as confirmed customer cancellation or permanent churn.

## Customer Population

Customers are included if they have at least one eligible
delivered order on or before 31 May 2018.

The customer identifier is `customer_unique_id`.

## Observation Dates

- Modelling cutoff: 31 May 2018
- Outcome window start: 1 June 2018
- Outcome window end: 29 August 2018
- Observation horizon: 90 days

## Label Definition

- `inactivity_label = 1`: No delivered order during the
  90-day outcome window.
- `inactivity_label = 0`: At least one delivered order during
  the 90-day outcome window.

## Historical and Future Information

Historical customer information is restricted to orders
purchased on or before the modelling cutoff.

Future order activity is used exclusively to construct
the outcome label.

Future information must not be used as a predictor.

## Limitations

The label measures the absence of a recorded delivered order.
It does not establish permanent churn, customer dissatisfaction,
or an intention to stop purchasing.

The analysis is limited by the available observation period
and the use of delivered orders as the eligible purchase event.