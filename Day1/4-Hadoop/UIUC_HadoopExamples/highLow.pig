a = LOAD 'NYSE-2000-2001.tsv' USING PigStorage('\t') AS (exchange::chararray, stock_symbol:chararray, date:chararray, stock_price_open:float, stock_price_high:float, stock_price_low:float, stock_price_close:float, stock_volume:float, stock_price_adj_close:float);
c = group a by stock_symbol;
d = foreach c generate group as symbol, MAX(a.stock_price_high) as high, MIN(a.stock_price_low) as low, SUM(a.stock_volume) as total_volume;
e = ORDER d by high DESC;
EXPLAIN e;
dump e;
