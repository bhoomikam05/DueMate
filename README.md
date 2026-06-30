# DueMate – AI Powered Productivity Assistant

## Overview

DueMate is an AI-powered productivity application developed using Flutter to help students and professionals efficiently manage their daily tasks, deadlines, and productivity. The application combines intelligent task management with AI-powered assistance to reduce procrastination, improve focus, and increase productivity.

The application is available as:

* Android APK
* Web Application (Firebase Hosting on Google Cloud Platform)

---

# Problem Statement

Many students and professionals struggle to:

* Forget assignment deadlines
* Delay important work
* Feel overwhelmed by large tasks
* Lose productivity due to poor planning
* Lack personalized guidance while studying

Existing task management applications simply store tasks but do not actively assist users in completing them.

---

# Solution

DueMate solves this problem by combining traditional task management with Artificial Intelligence.

Instead of only storing tasks, the application helps users:

* Organize work
* Break large tasks into smaller manageable steps
* Chat with an AI assistant
* Detect procrastination
* Receive productivity suggestions
* Plan urgent work using Panic Mode

---

# Features

### User Authentication

* Secure Email & Password Login
* Firebase Authentication
* User Registration
* Persistent Login

---

### Task Management

* Create Tasks
* Edit Tasks
* Delete Tasks
* Mark Tasks as Completed
* View Pending Tasks

---

### AI Chat Assistant

Users can directly interact with an AI assistant for:

* Productivity advice
* Study guidance
* Coding help
* Time management
* Motivation
* General questions

Powered using **Groq API**.

---

### AI Task Breakdown

Large tasks can be converted into smaller actionable steps automatically.

Example:

Input:

Prepare Machine Learning Viva

Output:

* Read syllabus
* Practice programs
* Revise algorithms
* Prepare viva questions
* Practice presentation

---

### Procrastination Detector

The application analyzes pending work and suggests productivity improvements whenever procrastination is detected.

---

### Panic Mode

When users are overloaded with work, Panic Mode creates an immediate action plan by prioritizing tasks.

---

### Responsive UI

* Mobile Friendly
* Clean Interface
* Easy Navigation

---

# Technologies Used

Frontend

* Flutter
* Dart

Backend

* Firebase

Authentication

* Firebase Authentication

Database

* Cloud Firestore

Artificial Intelligence

* Groq API (LLM)

Hosting

* Firebase Hosting

Cloud Platform

* Google Cloud Platform

Version Control

* Git
* GitHub

---

# Google Technologies Used

* Google Cloud Platform
* Firebase Authentication
* Cloud Firestore
* Firebase Hosting

---

# Project Architecture

Flutter Application

↓

Firebase Authentication

↓

Cloud Firestore

↓

Groq AI API

↓

Firebase Hosting

↓

Google Cloud Platform

---

# Login Credentials (For Evaluation)

The judges may either create a new account or use the demo account.

Demo Login

Email

[admin@gmail.com](mailto:admin@gmail.com)

Password

admin123

---

# How to Login

1. Open the application.
2. Click Login.
3. Enter the demo credentials above or create a new account using Sign Up.
4. After successful authentication, the Home Screen will appear.

---

# How to Use the Application

## Step 1

Login or Register.

---

## Step 2

Add tasks from the Home Screen.

---

## Step 3

Manage your daily work by updating task status.

---

## Step 4

Use AI Chat whenever assistance is required.

Examples:

* Explain Binary Search.
* Give me a study timetable.
* Motivate me to study.
* Help me prepare for interviews.

---

## Step 5

Use AI Task Breakdown.

Example:

Complete Hackathon Project

↓

Creates:

* Design UI
* Build Backend
* Connect Firebase
* Test Application
* Deploy

---

## Step 6

Open Procrastination Detector to analyze your pending work.

---

## Step 7

Use Panic Mode whenever deadlines are close.

The AI generates an optimized execution plan.

---

# AI Integration

DueMate uses the **Groq API** for all AI-powered features.

These include:

* AI Chat Assistant
* Task Breakdown
* Productivity Suggestions
* Panic Mode

For security reasons, the actual API key is **not included** in the public repository.

Developers must add their own Groq API Key inside:

lib/constants.dart

Replace:

YOUR_API_KEY_HERE

with

Your Groq API Key

---

# Firebase Configuration

The application uses Firebase for:

* User Authentication
* Firestore Database
* Hosting

Firebase services configured:

* Authentication
* Cloud Firestore
* Hosting

---

# Running the Project Locally

Clone Repository

git clone YOUR_GITHUB_LINK

Open Project

cd duemate

Install Packages

flutter pub get

Add your Groq API Key

Open

lib/constants.dart

Replace

YOUR_API_KEY_HERE

with your Groq API key.

Run

flutter run

---

# Web Deployment

Hosted using Firebase Hosting on Google Cloud Platform.

Deployment URL

https://duemate-b2a18.web.app

---

# Android APK

An installable Android APK is provided below. Download and install it on an Android device to test the application. If prompted during installation, allow installation from unknown sources.

Simply install the APK and start using the application without any additional setup.

https://drive.google.com/file/d/1PO17pOwfOBO4ziSOQkG5HSwQrh1-EoOW/view?usp=sharing

---



---

# Future Enhancements

* Push Notifications
* Calendar Integration
* Google Sign-In
* Team Collaboration
* Voice Commands
* AI Analytics Dashboard
* Smart Reminder System
* Offline Support

---

# Developed For

Hackathon Submission

Built using Flutter, Firebase, Google Cloud Platform, and Groq AI.
