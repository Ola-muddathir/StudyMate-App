package com.example.studymate

import com.example.studymate.data.Priority
import com.example.studymate.data.Task
import org.junit.Assert.*
import org.junit.Test

class PriorityTest {

    @Test
    fun `valid priorities return true`() {
        assertTrue(Priority.isValid(Priority.LOW))
        assertTrue(Priority.isValid(Priority.MEDIUM))
        assertTrue(Priority.isValid(Priority.HIGH))
    }

    @Test
    fun `unknown or blank priority returns false`() {
        assertFalse(Priority.isValid("URGENT"))
        assertFalse(Priority.isValid(""))
        assertFalse(Priority.isValid("   "))
    }

    @Test
    fun `priority validation is case sensitive`() {
        assertFalse(Priority.isValid("high"))
    }

    @Test
    fun `default task values match expected defaults`() {
        val task = Task(
            title = "Demo Task",
            courseId = 1,
            dueDate = 1735000000000L
        )
        assertEquals(0, task.taskId)
        assertEquals("", task.description)
        assertEquals(Priority.MEDIUM, task.priority)
        assertFalse(task.isCompleted)
        assertTrue(task.createdAt > 0L)
        assertEquals(3, Priority.ALL.size)
    }
}
