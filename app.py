

import streamlit as st
import pandas as pd
import plotly.express as px

st.set_page_config(
    page_title="Zippto Night Owl Dashboard",
    page_icon="🌙",
    layout="wide"
)

st.title("🌙 Zippto Night Owl – Business Analytics Dashboard")
st.caption("Midnight delivery performance | City analysis | Unit economics | Experiment")

@st.cache_data
def load_data():
    economics = pd.read_csv("unit_economics_city_hour_band.csv")
    experiment = pd.read_csv("experiment_weekly.csv")
    return economics, experiment

try:
    economics, experiment = load_data()

    st.sidebar.header("Dashboard Filters")

    cities = ["All"] + sorted(economics["city"].dropna().unique())
    selected_city = st.sidebar.selectbox("Select City", cities)

    bands = ["All"] + sorted(economics["hour_band"].dropna().unique())
    selected_band = st.sidebar.selectbox("Select Hour Band", bands)

    filtered = economics.copy()

    if selected_city != "All":
        filtered = filtered[filtered["city"] == selected_city]

    if selected_band != "All":
        filtered = filtered[filtered["hour_band"] == selected_band]

    total_orders = filtered["orders"].sum()
    total_gmv = filtered["gross_gmv"].sum()
    total_revenue = filtered["net_revenue"].sum()
    total_contribution = filtered["total_contribution"].sum()

    c1, c2, c3, c4 = st.columns(4)

    c1.metric("Total Orders", f"{total_orders:,.0f}")
    c2.metric("Gross GMV", f"₹{total_gmv:,.0f}")
    c3.metric("Net Revenue", f"₹{total_revenue:,.0f}")
    c4.metric("Total Contribution", f"₹{total_contribution:,.0f}")

    st.divider()

    st.subheader("1. City and Hour-Band Performance")

    orders_chart = px.bar(
        filtered,
        x="city",
        y="orders",
        color="hour_band",
        barmode="group",
        title="Orders by City and Hour Band",
        text_auto=True
    )

    st.plotly_chart(orders_chart, use_container_width=True)

    contribution_chart = px.bar(
        filtered,
        x="city",
        y="contribution_per_order",
        color="hour_band",
        title="Contribution per Order by City and Hour Band",
        barmode="group"
    )

    contribution_chart.add_hline(
        y=0,
        line_dash="dash",
        line_color="red"
    )

    st.plotly_chart(contribution_chart, use_container_width=True)

    st.subheader("2. Night-Time Profitability by City")

    night_data = economics[
        economics["hour_band"] == "00-03 Night"
    ].copy()

    night_data = night_data.sort_values("contribution_per_order")

    night_chart = px.bar(
        night_data,
        x="city",
        y="contribution_per_order",
        color="contribution_per_order",
        title="Night Contribution per Order by City",
        text_auto=".2f"
    )

    night_chart.add_hline(y=0, line_dash="dash")
    st.plotly_chart(night_chart, use_container_width=True)

    st.subheader("3. Unit Economics Details")
    st.dataframe(filtered, use_container_width=True)

    st.divider()

    st.subheader("4. Delivery Fee Experiment – Weekly Results")

    st.dataframe(experiment, use_container_width=True)

    experiment_chart = px.line(
        experiment,
        x="week",
        y="lift_pct",
        markers=True,
        title="Weekly Free-Delivery Lift (%)"
    )

    experiment_chart.add_hline(y=0, line_dash="dash")
    st.plotly_chart(experiment_chart, use_container_width=True)

    st.success("Dashboard data loaded successfully.")

except Exception as e:
    st.error("Unable to load dashboard data.")
    st.exception(e)

    st.success("Dashboard data loaded successfully.")

except Exception as e:
    st.error("Unable to load dashboard data.")
    st.exception(e)
