<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Create account | Student Management System</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,400;12..96,600;12..96,800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/auth.css">
</head>
<body>

  <section class="intro">
    <h1>Get your ID card.</h1>
    <p>Create a teacher or student account. It takes under a minute.</p>
  </section>

  <main class="stage">
    <div class="hang">
      <div class="lanyard" aria-hidden="true"></div>
      <div class="clip" aria-hidden="true"></div>

      <form class="card" id="authForm" data-mode="signup" data-name="fullName" method="post"
            action="${pageContext.request.contextPath}/signup" novalidate>

        <div class="card-head">
          <span class="badge" id="roleBadge">Student</span>
          <span class="college">New account</span>
        </div>

        <div class="roles" role="radiogroup" aria-label="Register as">
          <input type="radio" name="role" id="r-teacher" value="teacher" ${param.role == 'teacher' ? 'checked' : ''}>
          <label for="r-teacher">Teacher</label>
          <input type="radio" name="role" id="r-student" value="student" ${param.role != 'teacher' ? 'checked' : ''}>
          <label for="r-student">Student</label>
        </div>

        <div class="id-row" aria-hidden="true">
          <div class="avatar" id="avatar">?</div>
          <div class="who">
            <small>Registering as</small>
            <strong id="who" data-empty="Your name">Your name</strong>
          </div>
        </div>

        <div class="field">
          <label for="fullName">Full name</label>
          <input type="text" id="fullName" name="fullName" value="${fullNameValue}" autocomplete="name" required autofocus>
        </div>

        <div class="field">
          <label for="username">Username</label>
          <input type="text" id="username" name="username" value="${usernameValue}" autocomplete="username" required>
          <p class="hint">3-30 letters, numbers, dots or underscores.</p>
        </div>

        <div class="field">
          <label for="password">Password</label>
          <div class="input-wrap">
            <input type="password" id="password" name="password" autocomplete="new-password" data-pw required>
            <button type="button" class="toggle" id="toggle" aria-label="Show password" aria-pressed="false">Show</button>
          </div>
          <p class="hint">At least 8 characters.</p>
        </div>

        <div class="field">
          <label for="confirm">Confirm password</label>
          <input type="password" id="confirm" name="confirm" autocomplete="new-password" data-pw required>
        </div>

        <p class="err" id="err" role="alert">${error}</p>

        <button type="submit" class="btn">Create account</button>

        <p class="alt">Already registered? <a href="${pageContext.request.contextPath}/login">Sign in</a></p>

        <div class="barcode" id="barcode" aria-hidden="true"></div>
      </form>
    </div>
  </main>

<script src="${pageContext.request.contextPath}/js/auth.js"></script>
</body>
</html>
