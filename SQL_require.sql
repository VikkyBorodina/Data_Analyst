/* Step-Project
24.06.2025
by V.Borodina*/
/* Запити */

-- 1. Покажіть середню зарплату співробітників за кожен рік, до 2005 року.
SELECT EXTRACT(YEAR FROM sal.from_date) AS salary_year,
		ROUND(AVG(sal.salary),0) AS avg_salary
FROM employees.salaries sal
GROUP BY salary_year
HAVING salary_year BETWEEN MIN(salary_year) AND 2005
ORDER BY salary_year ASC;

-- 2. Покажіть середню зарплату співробітників по кожному відділу. Примітка: потрібно розрахувати по поточній зарплаті, та поточному відділу співробітників
SELECT dept.dept_name AS Departments,
		ROUND(AVG(sal.salary),0) AS "Average Salary"
FROM employees.departments dept
INNER JOIN employees.dept_emp demp
ON dept.dept_no = demp.dept_no AND demp.to_date > curdate()
INNER JOIN employees.salaries sal
ON demp.emp_no = sal.emp_no AND sal.to_date > curdate()
GROUP BY dept.dept_name;

-- 3. Покажіть середню зарплату співробітників по кожному відділу за кожний рік
SELECT EXTRACT(YEAR FROM sal.from_date) AS salary_year,
		dept.dept_name,
		ROUND(AVG(sal.salary),0) AS avg_salary
FROM employees.salaries sal
INNER JOIN employees.dept_emp AS demp
ON sal.emp_no = demp.emp_no
INNER JOIN employees.departments dept
ON demp.dept_no = dept.dept_no
GROUP BY salary_year, dept.dept_name;

-- 4. Покажіть відділи в яких зараз працює більше 15000 співробітників.
SELECT dept.dept_name AS department,
		COUNT(demp.emp_no) AS count_emp
FROM employees.departments dept
INNER JOIN employees.dept_emp demp
ON dept.dept_no = demp.dept_no AND demp.to_date > current_date()
GROUP BY dept.dept_name
HAVING COUNT(demp.emp_no) > 15000;

-- 5. Для менеджера який працює найдовше покажіть його номер, відділ, дату прийому на роботу, прізвище
WITH cte_max_mng AS
(
SELECT mng.emp_no,
		emp.hire_date,
        emp.last_name,
       TIMESTAMPDIFF(DAY, emp.hire_date, CURDATE()) AS days_worked
FROM employees.dept_manager mng
JOIN employees.employees emp ON mng.emp_no = emp.emp_no
WHERE mng.to_date > CURDATE()
ORDER BY emp.hire_date ASC
LIMIT 1
)
SELECT cte_max_mng.emp_no,
		dept.dept_name,
        cte_max_mng.hire_date,
		cte_max_mng.last_name
FROM cte_max_mng
INNER JOIN employees.dept_manager dmng
ON cte_max_mng.emp_no = dmng.emp_no
INNER JOIN employees.departments dept
ON dmng.dept_no = dept.dept_no;

-- 6. Покажіть топ-10 діючих співробітників компанії з найбільшою різницею між їх зарплатою і середньою зарплатою в їх відділі.
WITH emp_with_dept_sal AS
(
SELECT sal.emp_no,
		demp.dept_no,
		sal.salary
FROM employees.salaries sal
INNER JOIN employees.dept_emp demp
ON sal.emp_no = demp.emp_no AND demp.to_date > curdate()
WHERE sal.to_date > curdate()
),
avg_sal_by_dept AS
(
SELECT dept_no,
		AVG(salary) AS avg_dept_sal
FROM emp_with_dept_sal
GROUP BY dept_no
)
SELECT emp.emp_no,
		emp.first_name,
        emp.last_name,
        emp_with_dept_sal.dept_no,
        dept.dept_name,
        emp_with_dept_sal.salary,
        avg_sal_by_dept.avg_dept_sal,
        abs(emp_with_dept_sal.salary - avg_sal_by_dept.avg_dept_sal) AS sal_diff
FROM employees.employees emp
INNER JOIN emp_with_dept_sal
ON emp.emp_no = emp_with_dept_sal.emp_no
INNER JOIN avg_sal_by_dept
ON emp_with_dept_sal.dept_no = avg_sal_by_dept.dept_no
INNER JOIN employees.departments dept
ON emp_with_dept_sal.dept_no = dept.dept_no
ORDER BY sal_diff DESC
LIMIT 10;

-- 7. Для кожного відділу покажіть другого по порядку менеджера. Необхідно вивести відділ, прізвище ім’я менеджера, 
-- дату прийому на роботу менеджера і дату коли він став менеджером відділу
WITH rank_manager AS
(
SELECT dept.dept_no,
		dept.dept_name,
        emp.emp_no,
		emp.first_name,
        emp.last_name,
        emp.hire_date,
        demp.from_date,
        ROW_NUMBER() OVER (PARTITION BY demp.dept_no ORDER BY demp.from_date) AS rank_mng
FROM employees.dept_manager demp
INNER JOIN employees.employees emp
ON demp.emp_no = emp.emp_no
INNER JOIN employees.departments dept
ON demp.dept_no = dept.dept_no
)
SELECT dept_name,
		first_name,
        last_name,
        hire_date,
        from_date
FROM rank_manager
WHERE rank_mng = 2
ORDER BY dept_name;