# Power BI Measures Reference

The DAX measures were created in the `_Measures` table in the Power BI Service semantic model. Their validated formulas remain in the hosted semantic model and were not exported as a standalone source file in the supplied archive.

The report uses measure groups covering:
- Executive KPIs
- Revenue and order activity
- RFM segmentation
- Cohort retention
- Retention prioritisation
- Predictive model evaluation

Use the semantic model as the authoritative source for the existing measure formulas. Do not recreate or replace validated measures without checking the hosted model and its actual column schema.

Important aggregation rules:
- Use weighted cohort retention (pooled active customers / pooled cohort size) when aggregating across cohorts.
- Do not sum monthly distinct active customer counts across months.
- Weight segment-level averages when aggregating across segments.
- Treat `ModelPerformance` metrics as one row per model.
- Do not sum repeated segment monetary values from action-priority rows.
