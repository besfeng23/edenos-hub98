import React, { useState } from 'react'
import '98.css'

export default function App() {
  const [showDialog, setShowDialog] = useState(false)
  const [jobs, setJobs] = useState([])

  async function runDemo() {
    try {
      const res = await fetch("/edenos-hub98/seed.json")
      const data = await res.json()
      setJobs([...jobs, ...data])
    } catch (error) {
      console.error('Failed to load demo data:', error)
      // Fallback demo data
      setJobs([...jobs, 
        {id:"D0001",action:"Demo Deploy","target":"Lambda","source":"Seed","status":"success"},
        {id:"D0002",action:"Demo Build","target":"Repo","source":"Seed","status":"failed"}
      ])
    }
  }

  return (
    <div style={{background:'#c0c0c0',minHeight:'100vh',fontFamily:'MS Sans Serif, sans-serif'}}>
      <div className='title-bar'>
        <div className='title-bar-text'>EdenOS Hub</div>
        <div className='title-bar-controls'>
          <button aria-label='Minimize'></button>
          <button aria-label='Maximize'></button>
          <button aria-label='Close'></button>
        </div>
      </div>
      <div style={{display:'grid',gridTemplateColumns:'220px 1fr',gap:8,padding:8}}>
        <div className='window'>
          <div className='title-bar'><div className='title-bar-text'>Navigation</div></div>
          <div className='window-body'>
            <button onClick={runDemo}>Run Demo</button>
            <button>Jobs</button>
            <button>Proof Vault</button>
            <button>Integrations</button>
            <button>Settings</button>
          </div>
        </div>
        <div className='window'>
          <div className='title-bar'><div className='title-bar-text'>Jobs</div></div>
          <div className='window-body'>
            <table style={{width:'100%'}}>
              <thead><tr><th>ID</th><th>Action</th><th>Status</th></tr></thead>
              <tbody>
                {jobs.map((j,i)=>(
                  <tr key={i}><td>{j.id}</td><td>{j.action}</td><td>{j.status}</td></tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
      {showDialog && (
        <div className='window' style={{position:'fixed',right:20,bottom:20,width:300}}>
          <div className='title-bar'><div className='title-bar-text'>File download</div></div>
          <div className='window-body'>
            <p>Submitting Job…</p>
            <progress max='100' value='60'></progress>
            <div style={{display:'flex',justifyContent:'flex-end',gap:8,marginTop:8}}>
              <button className='default' onClick={()=>setShowDialog(false)}>OK</button>
              <button onClick={()=>setShowDialog(false)}>Cancel</button>
            </div>
          </div>
        </div>
      )}
      <div className='status-bar' style={{position:'fixed',bottom:0,left:0,right:0}}>
        <p className='status-bar-field'>Start ▾</p>
        <p className='status-bar-field'>Ready</p>
      </div>
    </div>
  )
}
