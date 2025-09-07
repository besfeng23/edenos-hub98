export async function fetchJobs() {
  return [
    {id:"N100",action:"NotionSync",target:"Page",source:"Notion",status:"success"},
    {id:"L200",action:"LinearTicket",target:"Issue",source:"Linear",status:"failed"},
    {id:"G300",action:"GitHubPR",target:"Repository",source:"GitHub",status:"pending"},
    {id:"S400",action:"SlackNotify",target:"Channel",source:"Slack",status:"success"}
  ]
}

export async function submitJob(jobData) {
  // Mock API call - simulate network delay
  await new Promise(resolve => setTimeout(resolve, 1000))
  
  return {
    id: `J${Date.now()}`,
    ...jobData,
    status: "pending",
    createdAt: new Date().toISOString()
  }
}

export async function getJobStatus(jobId) {
  // Mock status check
  await new Promise(resolve => setTimeout(resolve, 500))
  
  const statuses = ["pending", "running", "success", "failed"]
  return {
    id: jobId,
    status: statuses[Math.floor(Math.random() * statuses.length)],
    updatedAt: new Date().toISOString()
  }
}
