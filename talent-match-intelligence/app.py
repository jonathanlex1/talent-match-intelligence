import streamlit as st
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from sqlalchemy import create_engine, text
from langchain_groq import ChatGroq
from langchain_core.prompts import PromptTemplate
import os
from dotenv import load_dotenv

# ======================
# CONFIG
# ======================
load_dotenv()
GROQ_API_KEY = os.getenv("GROQ_API_KEY")

conn_str = (
    "mssql+pyodbc://localhost\\SQLEXPRESS/talent_match_intelligence_db?"
    "driver=ODBC+Driver+17+for+SQL+Server&trusted_connection=yes"
)
engine = create_engine(conn_str)

st.set_page_config(page_title="AI Talent Dashboard", layout="wide")
st.title("🤖 AI Talent Dashboard")

# ======================
# INPUT SECTION
# ======================
st.subheader("📋 Candidate Profile")

role_name = st.selectbox(
    "Role Name:",
    [
        "Brand Executive",
        "HRBP",
        "Sales Supervisor",
        "Finance Officer",
        "Supply Planner",
        "Data Analyst",
    ],
)

grade = st.selectbox("Job Level:", ["III", "IV", "V"])
role_purpose = st.text_area("Role Purpose", placeholder="1–2 sentences to describe role outcome")

try:
    with engine.connect() as conn:
        q = text("SELECT DISTINCT employee_id FROM employees WHERE position=:r AND grade=:g")
        res = conn.execute(q, {"r": role_name, "g": grade})
        employee_ids = [row[0] for row in res]
    selected_benchmarks = st.multiselect(
        "Select Benchmark Employee IDs (max 3):", employee_ids, max_selections=3
    )
except Exception as e:
    st.error(f"❌ Error fetching employee IDs: {e}")
    st.stop()

# ======================
# ACTION BUTTON
# ======================
if st.button("🚀 Generate & Visualize Talent Match"):
    if not selected_benchmarks:
        st.warning("⚠️ Please select at least one benchmark employee.")
        st.stop()

    try:
        # ======================
        # 1️⃣ AI GENERATION
        # ======================
        st.info("🧠 Generating job insights with LLM...")

        llm = ChatGroq(
            api_key=GROQ_API_KEY,
            model_name="openai/gpt-oss-120b",
            temperature=0.1,
            max_tokens=800,
        )

        prompt = PromptTemplate.from_template(
            """
You are an HR expert. Based on:
- Role Name: {role_name}
- Job Level: {grade}
- Role Purpose: {role_purpose}
- Benchmark Employees: {selected_benchmarks}

Generate:
1. Job Requirements (bullets)
2. Job Description (short paragraph)
3. Key Competencies (bullets)
"""
        )

        chain = prompt | llm
        ai_output = chain.invoke(
            {
                "role_name": role_name,
                "grade": grade,
                "role_purpose": role_purpose,
                "selected_benchmarks": selected_benchmarks,
            }
        )

        st.subheader("📄 Generated Job Profile")
        st.write(ai_output.content)

        # ======================
        # 2️⃣ EXECUTE STORED PROCEDURE
        # ======================
        st.info("⚙️ Running talent match calculation...")
        ids_str = ",".join(selected_benchmarks)

        with engine.begin() as conn:
            conn.execute(text("EXEC sp_calculate_talent_match @benchmark_ids = :b"), {"b": ids_str})
            df = pd.read_sql(
                "SELECT DISTINCT * FROM talent_match_results ORDER BY final_match_rate DESC", conn
            )

        if df.empty:
            st.warning("⚠️ No results found in talent_match_results.")
            st.stop()

        st.success("✅ Talent Match Calculated Successfully!")

        # ======================
        # 3️⃣ VISUALIZATION SECTION
        # ======================

        # 3.1 Match Rate Distribution
        st.subheader("📊 Match-rate Distribution")
        fig_dist = px.histogram(df, x="final_match_rate", nbins=20, title="Distribution of Final Match Rate")
        st.plotly_chart(fig_dist, use_container_width=True)

        # 3.2 Strengths & Gaps
        tgv_cols = [
            "motivation_and_drive",
            "leadership_and_influence",
            "creativity_and_innovation_orientation",
            "social_orientation_and_collaboration",
            "adaptability_and_stress_tolerance",
            "conscientiousness_and_reliability",
            "cognitive_complexity_and_problem_solving",
            "cultural_and_values_urgency",
        ]

        st.subheader("💪 Strengths and Gaps across TGVs")
        tgv_means = df[tgv_cols].mean().sort_values(ascending=False)

        col1, col2 = st.columns(2)
        col1.plotly_chart(
            px.bar(x=tgv_means.index, y=tgv_means.values, title="Average TGV Match Rates"),
            use_container_width=True,
        )
        col2.plotly_chart(
            px.bar(
                x=tgv_means.sort_values().index,
                y=tgv_means.sort_values().values,
                title="Lowest TGV Match Rates",
            ),
            use_container_width=True,
        )

        # 3.3 Radar Chart
        st.subheader("🧭 Benchmark vs Candidate Comparison (Radar)")
        emp = st.selectbox("Select Employee:", df["fullname"].unique())
        cand = df[df["fullname"] == emp][tgv_cols].iloc[0]
        bench = df[tgv_cols].mean()

        radar = go.Figure()
        radar.add_trace(go.Scatterpolar(r=cand, theta=tgv_cols, fill="toself", name=emp))
        radar.add_trace(go.Scatterpolar(r=bench, theta=tgv_cols, fill="toself", name="Benchmark Avg"))
        radar.update_layout(
            polar=dict(radialaxis=dict(visible=True, range=[0, 100])),
            title=f"Radar Chart: {emp} vs Benchmark",
        )
        st.plotly_chart(radar, use_container_width=True)

        # 3.4 Heatmap
        st.subheader("🔥 TGV Heatmap per Candidate")
        heatmap = px.imshow(
            df.set_index("fullname")[tgv_cols],
            color_continuous_scale="Viridis",
            title="TGV Match Heatmap",
        )
        st.plotly_chart(heatmap, use_container_width=True)

        # 3.5 Summary Insights
        st.subheader("🧠 Summary Insights")
        top = df.loc[df["final_match_rate"].idxmax()]
        st.markdown(
            f"""
        **🏆 Top Candidate:** `{top.fullname}`  
        **Final Match Rate:** `{top.final_match_rate:.2f}%`  
        **Key Strength:** `{tgv_means.idxmax()}`  
        **Improvement Area:** `{tgv_means.idxmin()}`  
        """
        )

    except Exception as e:
        st.error(f"❌ Error during processing: {e}")
