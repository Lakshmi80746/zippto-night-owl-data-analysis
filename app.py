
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

    cities = ["All"] + sorted(economics["city"].dropna().unique().tolist())
    selected_city = st.sidebar.selectbox("Select City", cities)

    bands = ["All"] + sorted(economics["hour_band"].dropna().unique().tolist())
    selected_band = st.sidebar.selectbox("Select Hour Band", bands)

    filtered = economics.copy()

    if selected_city != "All":
        filtered = filtered[filtered["city"] == selected_city]

    if selected_band != "All":
        filtered = filtered[filtered["hour_band"] == selected_band]

    if filtered.empty:
        st.warning("No data available for these filters.")
    else:
        orders = filtered["orders"].sum()
        gmv = filtered["gross_gmv"].sum()
        revenue = filtered["net_revenue"].sum()
        contribution = filtered["total_contribution"].sum()

        c1, c2, c3, c4 = st.columns(4)
        c1.metric("Total Orders", f"{orders:,.0f}")
        c2.metric("Gross GMV", f"₹{gmv:,.0f}")
        c3.metric("Net Revenue", f"₹{revenue:,.0f}")
        c4.metric("Total Contribution", f"₹{contribution:,.0f}")

        st.divider()
        st.subheader("City and Hour-Band Performance")

        chart1 = px.bar(
            filtered,
            x="city",
            y="orders",
            color="hour_band",
            barmode="group",
            title="Orders by City and Hour Band"
        )
        st.plotly_chart(chart1, use_container_width=True)

        chart2 = px.bar(
            filtered,
            x="city",
            y="contribution_per_order",
            color="hour_band",
            barmode="group",
            title="Contribution per Order by City and Hour Band"
        )
        st.plotly_chart(chart2, use_container_width=True)

        st.subheader("Unit Economics Details")
        st.dataframe(filtered, use_container_width=True)

    st.divider()
    st.subheader("Delivery Fee Experiment – Weekly Results")

    st.dataframe(experiment, use_container_width=True)

    if "week" in experiment.columns and "lift_pct" in experiment.columns:
        chart3 = px.line(
            experiment,
            x="week",
            y="lift_pct",
            markers=True,
            title="Weekly Free-Delivery Lift (%)"
        )
        st.plotly_chart(chart3, use_container_width=True)

    st.success("Dashboard data loaded successfully.")

except Exception as e:
    st.error("Unable to load dashboard data.")
    st.exception(e)
