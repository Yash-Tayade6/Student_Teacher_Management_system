<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sign in | Student Management System</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,400;12..96,600;12..96,800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/auth.css">
</head>
<body>

  <section class="intro">
    <h1>Every student. One register.</h1>
    <p>Teachers sign in to manage student records. Students sign in to see their own.</p>
  </section>

  <main class="stage">
    <div class="hang">
      <div class="lanyard" aria-hidden="true"></div>
      <div class="clip" aria-hidden="true"></div>

      <form class="card" id="authForm" data-mode="login" data-name="username" method="post"
            action="${pageContext.request.contextPath}/login" novalidate>

        <div class="card-head">
          <span class="badge" id="roleBadge">Teacher</span>
          <span class="college">Student Management</span>
        </div>

        <div class="roles" role="radiogroup" aria-label="Sign in as">
          <input type="radio" name="role" id="r-teacher" value="teacher" ${param.role != 'student' ? 'checked' : ''}>
          <label for="r-teacher">Teacher</label>
          <input type="radio" name="role" id="r-student" value="student" ${param.role == 'student' ? 'checked' : ''}>
          <label for="r-student">Student</label>
        </div>

        <div class="id-row" aria-hidden="true">
          <div class="avatar" id="avatar">?</div>
          <div class="who">
            <small>Signing in as</small>
            <strong id="who" data-empty="Your username">Your username</strong>
          </div>
        </div>

        <div class="field">
          <label for="username">Username</label>
          <input type="text" id="username" name="username" autocomplete="username" required autofocus>
        </div>

        <div class="field">
          <label for="password">Password</label>
          <div class="input-wrap">
            <input type="password" id="password" name="password" autocomplete="current-password" data-pw required>
            <button type="button" class="toggle" id="toggle" aria-label="Show password" aria-pressed="false">Show</button>
          </div>
        </div>

        <p class="ok" role="status">${param.registered == '1' ? 'Account created. Sign in to continue.' : ''}</p>
        <p class="err" id="err" role="alert">${error}</p>

        <button type="submit" class="btn">Sign in</button>

        <p class="alt">New here? <a href="${pageContext.request.contextPath}/signup">Create an account</a></p>

        <div class="barcode" id="barcode" aria-hidden="true"></div>
      </form>
    </div>
  </main>

<script src="${pageContext.request.contextPath}/js/auth.js"></script>
</body>
</html>
