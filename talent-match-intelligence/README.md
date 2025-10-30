



## 🚀 Installation Guide for AI Talent Dashboard

This guide explains how to set up and run the AI Talent Dashboard app locally.

### 1️⃣ Prerequisites

Before running this project, make sure you have:

Python 3.10+

Microsoft SQL Server (with SQL Server Management Studio / SSMS)

ODBC Driver 17 for SQL Server

Groq API Key (for LLM generation)

pip (Python package manager)

### 2️⃣ Database Setup

Open SQL Server Management Studio (SSMS)
Ensure your local instance (e.g. localhost\SQLEXPRESS) is running.

Create a new database

CREATE DATABASE talent_match_intelligence_db;


Upload tables into the database
Import your CSV files into the database, such as:

employees.csv

tv_tgv_pivot.csv

You can use SSMS → Right-click on your database → Tasks → Import Flat File → select each CSV file and follow the wizard.

(Optional)
Ensure stored procedure sp_calculate_talent_match is created in the same database.
This procedure will be executed from the app to calculate talent matching results.

### 3️⃣ Environment Configuration

Create a .env file in the project root directory, and add your Groq API key:

GROQ_API_KEY=your_groq_api_key_here


You can get a free Groq API key at https://console.groq.com/
.

### 4️⃣ Install Dependencies

In your terminal, navigate to the project directory and run:

pip install -r requirements.txt


Example of requirements.txt:

streamlit
pandas
plotly
sqlalchemy
pyodbc
python-dotenv
langchain
langchain-groq

### 5️⃣ Run the App

Once everything is set up, start the Streamlit app by running:

streamlit run app.py

### 6️⃣ Access the Dashboard

Open the URL shown in the terminal, usually:

http://localhost:8501


You’ll see the AI Talent Dashboard interface where you can:

Select a role and grade

Input benchmark employees

Generate job requirements using the Groq LLM

Run stored procedure sp_calculate_talent_match

Visualize match distributions, radar charts, and heatmaps interactively
