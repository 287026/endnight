<template>
  <div class="analysis-page">
    <div class="orb orb-a"></div>
    <div class="orb orb-b"></div>

    <div class="page-inner">
      <header class="page-header">
        <div class="header-copy">
          <div class="brand-chip">🤖 AI 学习分析</div>
          <h1>你的学习能力画像</h1>
          <p>基于考试成绩、逐题明细和本机刷题记录，自动生成趋势、能力雷达与提升建议。</p>
        </div>
        <div class="header-actions">
          <el-select v-model="selectedStudent" class="student-select" placeholder="选择考生">
            <el-option v-for="name in students" :key="name" :label="name" :value="name" />
          </el-select>
          <el-button round @click="router.push('/home')">返回首页</el-button>
        </div>
      </header>

      <div v-if="loading" class="card loading-card">
        <el-skeleton :rows="6" animated />
      </div>

      <div v-else-if="loadError" class="card empty-card">
        <el-empty :description="loadError" :image-size="90">
          <el-button type="primary" round @click="loadAll">重新加载</el-button>
        </el-empty>
      </div>

      <template v-else-if="records.length">
        <section class="kpi-grid">
          <div v-for="item in kpis" :key="item.label" class="kpi-card">
            <span class="kpi-icon">{{ item.icon }}</span>
            <div class="kpi-value">{{ item.value }}<small v-if="item.unit">{{ item.unit }}</small></div>
            <div class="kpi-label">{{ item.label }}</div>
          </div>
        </section>

        <section class="chart-grid">
          <div class="card chart-card">
            <div class="card-head">
              <h3>成绩趋势</h3>
              <span class="card-hint">按交卷时间排序 · 得分率</span>
            </div>
            <div v-if="gradedRecords.length" ref="trendRef" class="chart"></div>
            <el-empty v-else description="暂无已批阅考试" :image-size="70" />
          </div>

          <div class="card chart-card">
            <div class="card-head">
              <h3>能力雷达</h3>
              <span class="card-hint">按试卷主题归并</span>
            </div>
            <div ref="radarRef" class="chart"></div>
          </div>
        </section>

        <section class="bottom-grid">
          <div class="card">
            <div class="card-head">
              <h3>题型掌握度</h3>
              <span class="card-hint">最近 {{ detailRecords.length }} 场已批阅考试</span>
            </div>
            <div v-if="typeStats.some(t => t.count)" class="type-list">
              <div v-for="t in typeStats" :key="t.type" class="type-row">
                <div class="type-head">
                  <span>{{ t.label }}</span>
                  <strong :style="{ color: progressColor(t.rate) }">{{ t.rate.toFixed(1) }}%</strong>
                </div>
                <el-progress
                  :percentage="Math.round(t.rate)"
                  :stroke-width="10"
                  :show-text="false"
                  :color="progressColor(t.rate)"
                />
                <div class="type-sub">
                  得分 {{ t.earned }} / {{ t.total }} · 作答 {{ t.count }} 题 · 完全正确 {{ t.correct }} 题
                </div>
              </div>
            </div>
            <el-empty v-else description="暂无答题明细" :image-size="70" />
          </div>

          <div class="card">
            <div class="card-head">
              <h3>个性化学习建议</h3>
              <span class="card-hint">规则引擎生成</span>
            </div>
            <ul class="suggestion-list">
              <li v-for="(text, index) in suggestions" :key="index">
                <span class="dot" :class="'dot-' + (index % 3)"></span>
                <span>{{ text }}</span>
              </li>
            </ul>

            <div v-if="weakestPaper" class="weak-box">
              <span class="weak-label">最需加强</span>
              <strong>{{ weakestPaper.name }}</strong>
              <span class="weak-rate">{{ weakestPaper.avg.toFixed(1) }}%</span>
            </div>
            <div v-if="strongestPaper" class="weak-box strong">
              <span class="weak-label">当前优势</span>
              <strong>{{ strongestPaper.name }}</strong>
              <span class="weak-rate">{{ strongestPaper.avg.toFixed(1) }}%</span>
            </div>
          </div>
        </section>

        <p class="footnote">
          分析范围：{{ records.length }} 场考试（{{ gradedRecords.length }} 场已批阅）；
          刷题数据来自本机 localStorage，换设备后统计会变化。
        </p>
      </template>

      <div v-else class="card empty-card">
        <el-empty description="暂无考试记录，先完成一场考试再来分析吧">
          <el-button type="primary" round @click="router.push('/exam/list')">去参加考试</el-button>
        </el-empty>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import * as echarts from 'echarts'
import request from '@/utils/request'

const router = useRouter()

const loading = ref(true)
const loadError = ref('')
const allRecords = ref([])
const students = ref([])
const selectedStudent = ref('')
const detailCache = ref({})
const detailRecords = ref([])

const trendRef = ref(null)
const radarRef = ref(null)
let trendChart = null
let radarChart = null

const records = computed(() =>
  allRecords.value.filter(item => item.studentName === selectedStudent.value)
)

const gradedRecords = computed(() =>
  records.value
    .filter(item => item.status === '已批阅')
    .sort((a, b) => new Date(a.endTime || a.startTime) - new Date(b.endTime || b.startTime))
)

const recordRate = (record) => {
  const total = Number(record.paper?.totalScore || 100)
  if (!total) return 0
  return Math.min(100, (Number(record.score || 0) / total) * 100)
}

const paperStats = computed(() => {
  const map = new Map()
  for (const record of gradedRecords.value) {
    const name = record.paper?.name || `试卷 ${record.examId}`
    const rate = recordRate(record)
    if (!map.has(name)) {
      map.set(name, { name, rates: [], best: 0 })
    }
    const item = map.get(name)
    item.rates.push(rate)
    item.best = Math.max(item.best, rate)
  }
  return [...map.values()].map(item => ({
    ...item,
    avg: item.rates.reduce((sum, n) => sum + n, 0) / item.rates.length
  }))
})

const avgRate = computed(() => {
  if (!gradedRecords.value.length) return 0
  return gradedRecords.value.reduce((sum, item) => sum + recordRate(item), 0) / gradedRecords.value.length
})

const bestScore = computed(() =>
  gradedRecords.value.reduce((best, item) => Math.max(best, Number(item.score || 0)), 0)
)

const passRate = computed(() => {
  if (!gradedRecords.value.length) return 0
  const passed = gradedRecords.value.filter(item => recordRate(item) >= 60).length
  return (passed / gradedRecords.value.length) * 100
})

const practiceStats = computed(() => {
  try {
    const raw = JSON.parse(localStorage.getItem('practiceRecords') || '{}')
    const list = Object.values(raw)
    const answered = list.filter(item => item && item.isAnswered)
    const correct = answered.filter(item => item.isCorrect)
    return {
      count: answered.length,
      accuracy: answered.length ? (correct.length / answered.length) * 100 : 0
    }
  } catch (error) {
    return { count: 0, accuracy: 0 }
  }
})

const kpis = computed(() => [
  { icon: '📝', label: '考试场次', value: records.value.length, unit: '场' },
  { icon: '📊', label: '平均得分率', value: avgRate.value.toFixed(1), unit: '%' },
  { icon: '🏆', label: '最高分', value: bestScore.value, unit: '分' },
  { icon: '✅', label: '及格率', value: passRate.value.toFixed(0), unit: '%' },
  { icon: '📚', label: '本机刷题', value: practiceStats.value.count, unit: '题' },
  { icon: '🎯', label: '刷题正确率', value: practiceStats.value.accuracy.toFixed(0), unit: '%' }
])

const dimensions = [
  { key: 'java', label: 'Java 基础', pattern: /java|基础/i },
  { key: 'spring', label: 'Spring 框架', pattern: /spring|框架/i },
  { key: 'db', label: '数据库', pattern: /数据库|sql|mysql/i },
  { key: 'network', label: '网络与系统', pattern: /网络|操作系统|tcp|系统/i },
  { key: 'arch', label: '架构与设计', pattern: /架构|设计|性能|ai/i }
]

const radarValues = computed(() => {
  const buckets = dimensions.map(() => [])
  for (const item of paperStats.value) {
    const index = dimensions.findIndex(dim => dim.pattern.test(item.name))
    if (index >= 0) buckets[index].push(item.avg)
  }
  return dimensions.map((dim, index) => {
    const list = buckets[index]
    return {
      ...dim,
      value: list.length ? Number((list.reduce((sum, n) => sum + n, 0) / list.length).toFixed(1)) : 0
    }
  })
})

const typeLabels = {
  CHOICE: '选择题',
  JUDGE: '判断题',
  TEXT: '简答题'
}

const typeStats = computed(() => {
  const acc = {
    CHOICE: { type: 'CHOICE', label: typeLabels.CHOICE, total: 0, earned: 0, count: 0, correct: 0 },
    JUDGE: { type: 'JUDGE', label: typeLabels.JUDGE, total: 0, earned: 0, count: 0, correct: 0 },
    TEXT: { type: 'TEXT', label: typeLabels.TEXT, total: 0, earned: 0, count: 0, correct: 0 }
  }

  for (const record of detailRecords.value) {
    const detail = detailCache.value[record.id]
    if (!detail) continue
    const questionMap = new Map((detail.paper?.questions || []).map(q => [q.id, q]))
    for (const answer of detail.answerRecords || []) {
      const question = questionMap.get(answer.questionId)
      if (!question || !acc[question.type]) continue
      const fullScore = Number(question.paperScore || question.score || 0)
      acc[question.type].total += fullScore
      acc[question.type].earned += Number(answer.score || 0)
      acc[question.type].count += 1
      if (answer.isCorrect === 1) acc[question.type].correct += 1
    }
  }

  return Object.values(acc).map(item => ({
    ...item,
    rate: item.total ? (item.earned / item.total) * 100 : 0
  }))
})

const weakestPaper = computed(() => {
  const list = paperStats.value.filter(item => item.rates.length)
  if (!list.length) return null
  return [...list].sort((a, b) => a.avg - b.avg)[0]
})

const strongestPaper = computed(() => {
  const list = paperStats.value.filter(item => item.rates.length)
  if (!list.length) return null
  return [...list].sort((a, b) => b.avg - a.avg)[0]
})

const suggestions = computed(() => {
  const list = []
  if (!gradedRecords.value.length) {
    list.push('当前没有已批阅的考试，先去完成一场考试，系统才能生成分析。')
  } else if (avgRate.value >= 85) {
    list.push('整体得分率很稳定，可以尝试更高难度的试卷，保持每周一次模拟考试。')
  } else if (avgRate.value >= 70) {
    list.push('整体基础不错，建议把错题按知识点归类，集中补齐 1-2 个薄弱模块。')
  } else if (avgRate.value >= 60) {
    list.push('当前处于及格线附近，建议先复盘已批阅试卷的错题，再做同类题巩固。')
  } else {
    list.push('整体得分率偏低，建议从基础分类开始系统复习，再逐步提高试卷难度。')
  }

  if (weakestPaper.value) {
    list.push(`「${weakestPaper.value.name}」平均得分率 ${weakestPaper.value.avg.toFixed(1)}%，是当前最需要加强的试卷。`)
  }

  const weakestType = [...typeStats.value].filter(item => item.count).sort((a, b) => a.rate - b.rate)[0]
  if (weakestType && weakestType.rate < 70) {
    list.push(`${weakestType.label}得分率 ${weakestType.rate.toFixed(1)}%，建议针对性练习该题型。`)
  }

  if (practiceStats.value.count >= 5 && practiceStats.value.accuracy < 60) {
    list.push(`本机刷题正确率 ${practiceStats.value.accuracy.toFixed(0)}%，做完题后记得查看解析再进入下一题。`)
  }

  const trend = gradedRecords.value.slice(-3).map(recordRate)
  if (trend.length >= 2) {
    const delta = trend[trend.length - 1] - trend[0]
    if (delta >= 8) list.push('最近几场考试得分率在上升，保持当前复习节奏。')
    if (delta <= -8) list.push('最近几场考试得分率有所回落，建议暂停刷新题，先复盘错题。')
  }

  return list.slice(0, 4)
})

const progressColor = (rate) => {
  if (rate >= 80) return '#22b573'
  if (rate >= 60) return '#f0a020'
  return '#f05b5b'
}

const formatDate = (value) => {
  if (!value) return '-'
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return String(value).slice(5, 16)
  const pad = (n) => String(n).padStart(2, '0')
  return `${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}`
}

const renderCharts = () => {
  if (trendRef.value && gradedRecords.value.length) {
    trendChart = trendChart || echarts.init(trendRef.value)
    const dates = gradedRecords.value.map(item => formatDate(item.endTime || item.startTime))
    const rates = gradedRecords.value.map(item => Number(recordRate(item).toFixed(1)))
    trendChart.setOption({
      grid: { left: 48, right: 24, top: 28, bottom: 46 },
      tooltip: {
        trigger: 'axis',
        formatter: (params) => `${params[0].axisValue}<br/>得分率：${params[0].data}%`
      },
      xAxis: {
        type: 'category',
        data: dates,
        axisLine: { lineStyle: { color: '#dfe7f3' } },
        axisLabel: { color: '#7a8aa3', rotate: 28, fontSize: 11 }
      },
      yAxis: {
        type: 'value',
        min: 0,
        max: 100,
        axisLabel: { color: '#7a8aa3', formatter: '{value}%' },
        splitLine: { lineStyle: { color: '#eef2f8' } }
      },
      series: [{
        type: 'line',
        smooth: true,
        symbolSize: 7,
        data: rates,
        lineStyle: { width: 3, color: '#4f7cff' },
        itemStyle: { color: '#4f7cff' },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(79,124,255,0.28)' },
            { offset: 1, color: 'rgba(79,124,255,0.02)' }
          ])
        }
      }]
    })
  }

  if (radarRef.value) {
    radarChart = radarChart || echarts.init(radarRef.value)
    radarChart.setOption({
      tooltip: {},
      radar: {
        radius: '62%',
        indicator: radarValues.value.map(item => ({ name: item.label, max: 100 })),
        axisName: { color: '#5f6f88', fontSize: 12 },
        splitLine: { lineStyle: { color: '#e6edf7' } },
        splitArea: { areaStyle: { color: ['#fbfdff', '#f5f8ff'] } },
        axisLine: { lineStyle: { color: '#e6edf7' } }
      },
      series: [{
        type: 'radar',
        data: [{
          value: radarValues.value.map(item => item.value),
          name: selectedStudent.value,
          symbolSize: 6,
          lineStyle: { color: '#4f7cff', width: 2 },
          itemStyle: { color: '#4f7cff' },
          areaStyle: { color: 'rgba(79,124,255,0.2)' }
        }]
      }]
    })
  }
}

const resizeCharts = () => {
  trendChart?.resize()
  radarChart?.resize()
}

const loadDetails = async () => {
  const targets = gradedRecords.value.slice(-8)
  detailRecords.value = targets
  await Promise.all(targets.map(async (record) => {
    if (detailCache.value[record.id]) return
    try {
      const res = await request.get(`/api/exams/${record.id}`)
      detailCache.value[record.id] = res.data
    } catch (error) {
      console.warn('加载考试详情失败：', record.id, error)
    }
  }))
}

const syncCharts = async () => {
  await nextTick()
  trendChart?.dispose()
  radarChart?.dispose()
  trendChart = null
  radarChart = null
  renderCharts()
}

const loadAll = async () => {
  loading.value = true
  loadError.value = ''
  try {
    const res = await request.get('/api/exams/records')
    const list = Array.isArray(res.data) ? res.data : []
    allRecords.value = list
    students.value = [...new Set(list.map(item => item.studentName).filter(Boolean))]

    let savedName = ''
    try {
      const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')
      savedName = userInfo.realName || userInfo.username || ''
    } catch (error) {
      savedName = ''
    }

    if (students.value.includes(savedName)) {
      selectedStudent.value = savedName
    } else if (students.value.includes('张伟')) {
      selectedStudent.value = '张伟'
    } else {
      selectedStudent.value = students.value[0] || ''
    }

    await loadDetails()
    await syncCharts()
  } catch (error) {
    console.error(error)
    loadError.value = '无法加载考试成绩，请确认后端 8080 已启动后再重试。'
    ElMessage.error('加载学习分析数据失败')
  } finally {
    loading.value = false
  }
}

watch(selectedStudent, async () => {
  await loadDetails()
  await syncCharts()
})

onMounted(async () => {
  await loadAll()
  window.addEventListener('resize', resizeCharts)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', resizeCharts)
  trendChart?.dispose()
  radarChart?.dispose()
})
</script>

<style scoped>
.analysis-page {
  min-height: 100vh;
  position: relative;
  overflow: hidden;
  background: linear-gradient(135deg, #eef7ff 0%, #f6fbff 45%, #eef4ff 100%);
  padding: 32px 6vw 56px;
  box-sizing: border-box;
}

.orb {
  position: absolute;
  border-radius: 50%;
  filter: blur(10px);
  opacity: 0.45;
  pointer-events: none;
}

.orb-a {
  width: 420px;
  height: 420px;
  top: -160px;
  right: -80px;
  background: radial-gradient(circle, #b7d4ff 0%, transparent 70%);
}

.orb-b {
  width: 360px;
  height: 360px;
  bottom: -140px;
  left: -80px;
  background: radial-gradient(circle, #bdeee0 0%, transparent 70%);
}

.page-inner {
  position: relative;
  z-index: 1;
  max-width: 1240px;
  margin: 0 auto;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-end;
  gap: 24px;
  margin-bottom: 26px;
  flex-wrap: wrap;
}

.brand-chip {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 6px 14px;
  border-radius: 999px;
  background: rgba(79, 124, 255, 0.12);
  color: #3c63d8;
  font-size: 13px;
  font-weight: 600;
  margin-bottom: 10px;
}

.page-header h1 {
  margin: 0 0 8px;
  font-size: 30px;
  color: #22314a;
  letter-spacing: 1px;
}

.page-header p {
  margin: 0;
  color: #6f8098;
  font-size: 14px;
}

.header-actions {
  display: flex;
  gap: 12px;
  align-items: center;
}

.student-select {
  width: 160px;
}

.card {
  background: rgba(255, 255, 255, 0.92);
  border-radius: 18px;
  border: 1px solid rgba(216, 228, 246, 0.9);
  box-shadow: 0 12px 30px rgba(48, 91, 160, 0.08);
  padding: 22px 24px;
  box-sizing: border-box;
}

.loading-card {
  min-height: 280px;
}

.kpi-grid {
  display: grid;
  grid-template-columns: repeat(6, minmax(0, 1fr));
  gap: 14px;
  margin-bottom: 20px;
}

.kpi-card {
  background: #fff;
  border-radius: 16px;
  padding: 18px 16px;
  box-shadow: 0 8px 22px rgba(48, 91, 160, 0.07);
  border: 1px solid rgba(222, 232, 246, 0.9);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.kpi-card:hover {
  transform: translateY(-3px);
  box-shadow: 0 14px 28px rgba(48, 91, 160, 0.12);
}

.kpi-icon {
  font-size: 20px;
}

.kpi-value {
  margin-top: 8px;
  font-size: 26px;
  font-weight: 700;
  color: #22314a;
}

.kpi-value small {
  font-size: 12px;
  font-weight: 500;
  color: #8a9ab2;
  margin-left: 2px;
}

.kpi-label {
  margin-top: 4px;
  font-size: 12px;
  color: #8090a8;
}

.chart-grid {
  display: grid;
  grid-template-columns: 1.25fr 1fr;
  gap: 18px;
  margin-bottom: 20px;
}

.chart-card {
  min-height: 330px;
}

.card-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.card-head h3 {
  margin: 0;
  font-size: 16px;
  color: #22314a;
}

.card-hint {
  font-size: 12px;
  color: #93a1b5;
}

.chart {
  width: 100%;
  height: 270px;
}

.bottom-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 18px;
}

.type-list {
  display: flex;
  flex-direction: column;
  gap: 18px;
  margin-top: 10px;
}

.type-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 6px;
  color: #3d4d66;
  font-size: 14px;
}

.type-sub {
  margin-top: 6px;
  font-size: 12px;
  color: #8c9bb0;
}

.suggestion-list {
  list-style: none;
  padding: 0;
  margin: 8px 0 16px;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.suggestion-list li {
  display: flex;
  gap: 10px;
  font-size: 14px;
  line-height: 1.7;
  color: #4b5b73;
}

.dot {
  flex: 0 0 auto;
  width: 8px;
  height: 8px;
  border-radius: 50%;
  margin-top: 8px;
  background: #4f7cff;
}

.dot-1 { background: #22b573; }
.dot-2 { background: #f0a020; }

.weak-box {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 14px;
  border-radius: 12px;
  background: #fff5f2;
  border: 1px solid #ffe0d6;
  margin-top: 10px;
  font-size: 13px;
  color: #7a4a3a;
}

.weak-box.strong {
  background: #f1fbf5;
  border-color: #d4f2df;
  color: #2f6b48;
}

.weak-label {
  font-size: 12px;
  padding: 2px 8px;
  border-radius: 999px;
  background: rgba(240, 91, 91, 0.12);
  color: #c94a4a;
}

.weak-box.strong .weak-label {
  background: rgba(34, 181, 115, 0.14);
  color: #1f8a58;
}

.weak-rate {
  margin-left: auto;
  font-weight: 700;
}

.footnote {
  margin: 18px 4px 0;
  font-size: 12px;
  color: #93a1b5;
  text-align: center;
}

.empty-card {
  min-height: 320px;
  display: flex;
  align-items: center;
  justify-content: center;
}

@media (max-width: 1100px) {
  .kpi-grid {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }

  .chart-grid,
  .bottom-grid {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 640px) {
  .analysis-page {
    padding: 20px 16px 40px;
  }

  .kpi-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .page-header h1 {
    font-size: 24px;
  }
}
</style>
