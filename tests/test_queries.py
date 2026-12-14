import pytest

from run import connect, run_queries


@pytest.fixture(scope="module")
def con():
    return connect()


@pytest.fixture(scope="module")
def results(con):
    return run_queries(con)


def one(con, sql):
    return con.execute(sql).fetchone()[0]


def test_view_has_one_row_per_order(con):
    assert one(con, "SELECT COUNT(*) - COUNT(DISTINCT order_id) FROM delivered_orders") == 0


def test_joins_do_not_change_revenue(con):
    raw = one(con, """SELECT SUM(price) FROM order_items
                      JOIN orders USING (order_id) WHERE order_status = 'delivered'""")
    assert float(one(con, "SELECT SUM(revenue) FROM delivered_orders")) == pytest.approx(float(raw))


def test_every_query_returns_rows(results):
    assert len(results) == 7
    assert all(len(frame) for frame in results.values())


def test_segments_cover_every_customer_once(con, results):
    customers = one(con, "SELECT COUNT(DISTINCT customer_id) FROM delivered_orders")
    assert results["03_rfm_segments"]["customers"].sum() == customers


def test_pareto_ends_at_100_percent(results):
    assert results["04_category_pareto"]["cumulative_pct"].iloc[-1] == pytest.approx(100)
