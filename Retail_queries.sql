-- check row counts after import

select count(*) as rows_2009_2010 from dbo.[year 2009-2010];
select count(*) as rows_2009_2010 from dbo.[year 2010-2011];

-- SQLQuery11 original: dbo.RetailCombined already exists; do not rerun SELECT INTO.
-- The 2010-2011 source is labelled 2009-2010 in the original SourceSheet value.
-- combine both years and convert types safely
select Invoice, StockCode, Description, Quantity,

	coalesce(
		try_convert(datetime2, invoicedate, 120),
		try_convert(datetime2, invoicedate, 105)
		)as InvoiceDate,

		try_convert(decimal(10, 2), price)as Price,
		Customer_ID, Country, '2009-2010' as SourceSheet

into dbo.RetailCombined
from dbo.[year 2009-2010]

union all -- 纵向合并，保留重复记录，排列到一起 | union = 合并 + 自动去重

select Invoice, StockCode, Description, Quantity,

	coalesce(
		try_convert(datetime2, invoicedate, 120),
		try_convert(datetime2, invoicedate, 105)
		)as InvoiceDate,

		try_convert(decimal(10, 2), price)as Price,
		Customer_ID, Country, '2009-2010' as SourceSheet

from dbo.[year 2010-2011]