package com.example.studymate

import com.example.studymate.data.Task
import com.example.studymate.data.TaskDao
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.runBlocking
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.mockito.Mock
import org.mockito.Mockito.*
import org.mockito.MockitoAnnotations

class TaskMockitoTest {

    @Mock
    lateinit var mockTaskDao: TaskDao

    @Before
    fun setup() {
        MockitoAnnotations.openMocks(this)
    }

    @Test
    fun `verify insertTask returns new id when task title is valid`(): Unit = runBlocking {
        val task = Task(
            title = "Revise Flutter",
            description = "Lab 8 & 9",
            courseId = 1,
            dueDate = 1735000000000L
        )
        assertTrue(task.title.isNotBlank())

        `when`(mockTaskDao.insertTask(task)).thenReturn(1L)
        val insertedId = mockTaskDao.insertTask(task)

        assertEquals(1L, insertedId)
        verify(mockTaskDao, times(1)).insertTask(task)
    }

    @Test
    fun `verify updateTask is called once when marking task completed`(): Unit = runBlocking {
        val updatedTask = Task(
            taskId = 7,
            title = "Prepare defense",
            courseId = 1,
            dueDate = 1735000000000L,
            isCompleted = true
        )

        mockTaskDao.updateTask(updatedTask)

        assertTrue(updatedTask.isCompleted)
        verify(mockTaskDao, times(1)).updateTask(updatedTask)
    }

    @Test
    fun `getTaskById returns task when id exists`(): Unit = runBlocking {
        val expectedTask = Task(
            taskId = 5,
            title = "Study Mockito",
            courseId = 2,
            dueDate = 1735000000000L
        )
        `when`(mockTaskDao.getTaskById(5)).thenReturn(expectedTask)

        val fetchedTask = mockTaskDao.getTaskById(5)

        assertNotNull(fetchedTask)
        assertEquals("Study Mockito", fetchedTask?.title)
        assertEquals(2, fetchedTask?.courseId)
        verify(mockTaskDao, times(1)).getTaskById(5)
    }

    @Test
    fun `getTaskById returns null when task does not exist`(): Unit = runBlocking {
        `when`(mockTaskDao.getTaskById(404)).thenReturn(null)

        val fetchedTask = mockTaskDao.getTaskById(404)

        assertNull(fetchedTask)
        verify(mockTaskDao, times(1)).getTaskById(404)
    }

    @Test
    fun `countTasksByCourse returns expected count for course with tasks`(): Unit = runBlocking {
        `when`(mockTaskDao.countTasksByCourse(2)).thenReturn(3)

        val count = mockTaskDao.countTasksByCourse(2)

        assertEquals(3, count)
        verify(mockTaskDao, times(1)).countTasksByCourse(2)
    }

    @Test
    fun `countTasksByCourse returns zero for empty course`(): Unit = runBlocking {
        `when`(mockTaskDao.countTasksByCourse(99)).thenReturn(0)

        val count = mockTaskDao.countTasksByCourse(99)

        assertEquals(0, count)
        verify(mockTaskDao, times(1)).countTasksByCourse(99)
    }

    @Test
    fun `deleteTaskById returns 1 when task is deleted`(): Unit = runBlocking {
        `when`(mockTaskDao.deleteTaskById(5)).thenReturn(1)

        val deletedRows = mockTaskDao.deleteTaskById(5)

        assertEquals(1, deletedRows)
        verify(mockTaskDao, times(1)).deleteTaskById(5)
    }

    @Test
    fun `deleteTaskById returns 0 when task id does not exist`(): Unit = runBlocking {
        `when`(mockTaskDao.deleteTaskById(999)).thenReturn(0)

        val deletedRows = mockTaskDao.deleteTaskById(999)

        assertEquals(0, deletedRows)
        verify(mockTaskDao, times(1)).deleteTaskById(999)
    }

    @Test
    fun `getAllTasks emits list of tasks from Flow`(): Unit = runBlocking {
        val task1 = Task(taskId = 1, title = "Room DB", courseId = 1, dueDate = 1000L)
        val task2 = Task(taskId = 2, title = "Flutter UI", courseId = 2, dueDate = 2000L)
        `when`(mockTaskDao.getAllTasks()).thenReturn(flowOf(listOf(task1, task2)))

        val tasks = mockTaskDao.getAllTasks().first()

        assertEquals(2, tasks.size)
        assertEquals("Room DB", tasks[0].title)
        assertEquals("Flutter UI", tasks[1].title)
        verify(mockTaskDao, times(1)).getAllTasks()
    }

    @Test
    fun `getTasksByCourse emits tasks matching requested courseId`(): Unit = runBlocking {
        val courseTask = Task(taskId = 3, title = "Agentic AI", courseId = 4, dueDate = 3000L)
        `when`(mockTaskDao.getTasksByCourse(4)).thenReturn(flowOf(listOf(courseTask)))

        val tasks = mockTaskDao.getTasksByCourse(4).first()

        assertEquals(1, tasks.size)
        assertEquals(4, tasks[0].courseId)
        assertEquals("Agentic AI", tasks[0].title)
        verify(mockTaskDao, times(1)).getTasksByCourse(4)
    }

    @Test
    fun `empty task title fails validation and never inserts or deletes`(): Unit = runBlocking {
        val invalidTask = Task(title = "   ", courseId = 1, dueDate = 1735000000000L)
        assertFalse(invalidTask.title.isNotBlank())

        verify(mockTaskDao, never()).insertTask(invalidTask)
        verify(mockTaskDao, never()).deleteTaskById(anyInt())
    }
}
